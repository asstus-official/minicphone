import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

/// Builds a Flutter runner and exports its distributable output by platform.
Future<void> main(List<String> arguments) async {
  const platforms = ['android', 'windows', 'macos', 'ios', 'linux'];
  if (arguments.isEmpty || !platforms.contains(arguments.first)) {
    stderr.writeln(
      'Usage: dart tooling/build_platform.dart '
      '<android|windows|macos|ios|linux> [debug|release] '
      '[--collect-only | --test | --test-emulator] [Flutter options]',
    );
    exitCode = 64;
    return;
  }

  final platform = arguments.first;
  final options = arguments.skip(1).toList();
  final mode =
      options.isNotEmpty && ['debug', 'release'].contains(options.first)
      ? options.removeAt(0)
      : 'debug';
  final collectOnly = options.remove('--collect-only');

  try {
    if (!File('pubspec.yaml').existsSync() ||
        !File('tooling/build_platform.dart').existsSync()) {
      throw const FileSystemException('Run this command from src/app.');
    }
    if (options.remove('--test-emulator')) {
      if (platform != 'android' || mode != 'debug' || collectOnly) {
        throw const FormatException(
          'Emulator testing requires an Android debug run.',
        );
      }
      await _testAndroidOnEmulator(options);
      return;
    }
    if (options.remove('--test')) {
      if (mode != 'debug' || collectOnly) {
        throw const FormatException('Testing requires a debug run.');
      }
      final device = _buildOption(options, '--test-device');
      if (device == null) {
        throw const FormatException('Select a Flutter test device with CMake.');
      }
      options.remove('--test-device=$device');
      await _runLogged(platform, ['run', ...options, '--debug', '-d', device]);
      return;
    }
    final version = _buildVersion(options);
    if (!collectOnly) {
      await _run(_flutterExecutable(), [
        'build',
        platform == 'android' ? 'apk' : platform,
        '--$mode',
        ...options,
      ], runInShell: Platform.isWindows);
    }
    final artifact = await _collectBuild(
      platform,
      mode,
      options,
      _artifactStem(DateTime.now(), version),
    );
    stdout.writeln(artifact.path);
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = 64;
  } on FileSystemException catch (error) {
    stderr.writeln(error.message);
    exitCode = 1;
  } on ProcessException catch (error) {
    stderr.writeln(error.message);
    exitCode = error.errorCode == 0 ? 1 : error.errorCode;
  }
}

/// Runs a debug session on a booted Android emulator and records its output.
Future<void> _testAndroidOnEmulator(List<String> options) async {
  final selected = _buildOption(options, '--emulator');
  if (selected != null && !options.remove('--emulator=$selected')) {
    final index = options.lastIndexOf('--emulator');
    options.removeRange(index, index + 2);
  }
  final adb = _adbExecutable();
  final devices = await Process.run(adb, ['devices']);
  if (devices.exitCode != 0) {
    throw ProcessException(
      adb,
      ['devices'],
      '${devices.stderr}',
      devices.exitCode,
    );
  }
  final emulators = RegExp(
    r'^(emulator-\d+)\s+device\b',
    multiLine: true,
  ).allMatches(devices.stdout as String).map((match) => match[1]!).toList();
  if (emulators.isEmpty) {
    throw const FormatException('Start an Android emulator before testing.');
  }
  if (selected == null && emulators.length > 1) {
    throw FormatException(
      'Select APP_ANDROID_EMULATOR from ${emulators.join(", ")}.',
    );
  }
  final serial = selected ?? emulators.single;
  if (!emulators.contains(serial)) {
    throw FormatException('Android emulator $serial is unavailable.');
  }
  final boot = await Process.run(adb, [
    '-s',
    serial,
    'shell',
    'getprop',
    'sys.boot_completed',
  ]);
  if (boot.exitCode != 0 || (boot.stdout as String).trim() != '1') {
    throw FormatException(
      'Wait for Android emulator $serial to finish booting.',
    );
  }

  await _runLogged('android', [
    'run',
    ...options,
    '--debug',
    '-d',
    serial,
  ], logSuffix: '-$serial');
}

/// Streams a Flutter debug run to the terminal and to a local session log.
Future<void> _runLogged(
  String platform,
  List<String> arguments, {
  String logSuffix = '',
}) async {
  final logDir = Platform.environment['APP_TEST_LOG_DIR'];
  if (logDir == null) {
    throw const FormatException('Start session logging with the CMake script.');
  }
  final directory = Directory(logDir)..createSync(recursive: true);
  final timestamp = DateTime.timestamp().toIso8601String().replaceAll(':', '-');
  final logFile = File.fromUri(
    directory.uri.resolve('$timestamp$logSuffix.log'),
  )..createSync(exclusive: true);
  stdout.writeln('$platform test log: ${logFile.path}');
  final log = logFile.openSync(mode: FileMode.append);
  try {
    log.writeStringSync('$platform debug session started at $timestamp UTC\n');
    final flutter = _flutterExecutable();
    final process = await Process.start(
      flutter,
      arguments,
      runInShell: Platform.isWindows,
    );
    process.stdin.done.ignore();
    final input = stdin.listen(process.stdin.add);
    // Flutter debug links can carry session credentials.
    final localUrl = RegExp(
      r'(?:https?|wss?)://(?:127\.0\.0\.1|localhost|\[::1\]|0\.0\.0\.0)(?=[:/\s]|$)[^\s]*',
      caseSensitive: false,
    );

    Future<void> record(Stream<List<int>> stream, IOSink terminal) async {
      await for (final line
          in stream
              .transform(const Utf8Decoder(allowMalformed: true))
              .transform(const LineSplitter())) {
        terminal.writeln(line);
        log.writeStringSync(
          '${line.replaceAll(localUrl, "[local debug URL omitted]")}\n',
        );
      }
    }

    try {
      await Future.wait([
        record(process.stdout, stdout),
        record(process.stderr, stderr),
      ]);
      final result = await process.exitCode;
      log.writeStringSync('Flutter exited with code $result\n');
      if (result != 0) {
        throw ProcessException(
          flutter,
          arguments,
          'Flutter test session failed ($result). See ${logFile.path}.',
          result,
        );
      }
    } finally {
      process.kill();
      await input.cancel();
    }
  } finally {
    log.closeSync();
  }
}

/// Finds Android Platform-Tools for the current host.
String _adbExecutable() {
  final name = Platform.isWindows ? 'adb.exe' : 'adb';
  for (final variable in ['ANDROID_HOME', 'ANDROID_SDK_ROOT']) {
    final sdk = Platform.environment[variable];
    if (sdk != null) {
      final binary = File.fromUri(
        Directory(sdk).uri.resolve('platform-tools/$name'),
      );
      if (binary.existsSync()) return binary.path;
    }
  }
  return name;
}

/// Gets the version from pubspec and applies Flutter's explicit overrides.
String _buildVersion(List<String> options) {
  final versionLine = File('pubspec.yaml')
      .readAsLinesSync()
      .firstWhere((line) => line.startsWith('version:'), orElse: () => '');
  final pubspecVersion = versionLine
      .replaceFirst(RegExp(r'^version:[ \t]*'), '')
      .split('#')
      .first
      .trim()
      .replaceAll(RegExp(r'''^['"]|['"]$'''), '')
      .split('+');
  if (pubspecVersion.length > 2) {
    throw const FormatException('Invalid version in pubspec.yaml.');
  }
  final buildName =
      _buildOption(options, '--build-name') ?? pubspecVersion.first;
  final buildNumber =
      _buildOption(options, '--build-number') ??
      (pubspecVersion.length == 2 ? pubspecVersion.last : null);
  final version = buildNumber == null ? buildName : '$buildName+$buildNumber';
  if (!RegExp(r'^\d+(?:\.\d+)*(?:-[\w.-]+)?(?:\+[\w.-]+)?$')
      .hasMatch(version)) {
    throw const FormatException(
      'Provide a file-safe version in pubspec.yaml or the build options.',
    );
  }
  return version;
}

/// Reads either --option=value or --option value.
String? _buildOption(List<String> options, String name) {
  final index = options.lastIndexWhere(
    (value) => value == name || value.startsWith('$name='),
  );
  if (index == -1) return null;
  if (options[index] != name) return options[index].substring(name.length + 1);
  if (index + 1 == options.length || options[index + 1].startsWith('--')) {
    throw FormatException('Missing value for $name.');
  }
  return options[index + 1];
}

/// Uses the build host's local time and fixed English month abbreviations.
String _artifactStem(DateTime time, String version) {
  const months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];
  final year = _twoDigits(time.year % 100);
  final month = months[time.month - 1];
  final day = _twoDigits(time.day);
  final hour = _twoDigits(time.hour);
  final minute = _twoDigits(time.minute);
  return '$year$month$day-$hour$minute-$version';
}

String _twoDigits(int value) => value.toString().padLeft(2, '0');

/// Locates Flutter next to its Dart SDK, with a PATH fallback for standalone Dart.
String _flutterExecutable() {
  final name = Platform.isWindows ? 'flutter.bat' : 'flutter';
  final sdkBin = File(Platform.resolvedExecutable).parent.parent.parent.parent;
  final bundledFlutter = File.fromUri(sdkBin.uri.resolve(name));
  return bundledFlutter.existsSync() ? bundledFlutter.path : name;
}

/// Collects the artifact without changing Flutter's own intermediate paths.
Future<File> _collectBuild(
  String platform,
  String mode,
  List<String> options,
  String artifactStem,
) async {
  if (platform == 'android') {
    final source = File('build/app/outputs/flutter-apk/app-$mode.apk');
    if (!source.existsSync()) {
      throw FileSystemException('Expected APK at ${source.path}.');
    }
    final destination = _artifactFile('android', '$artifactStem.apk');
    destination.parent.createSync(recursive: true);
    final staging = destination.parent.createTempSync('.export-');
    final temporary = File.fromUri(staging.uri.resolve('artifact.apk'));
    try {
      source.copySync(temporary.path);
      return temporary.renameSync(destination.path);
    } finally {
      if (temporary.existsSync()) temporary.deleteSync();
      staging.deleteSync();
    }
  }

  final arch = switch (Abi.current()) {
    Abi.windowsArm64 || Abi.linuxArm64 => 'arm64',
    _ => 'x64',
  };
  final nativeMode = mode == 'debug' ? 'Debug' : 'Release';
  final simulator = platform == 'ios' && options.contains('--simulator');
  final products = Directory(switch (platform) {
    'windows' => 'build/windows/$arch/runner/$nativeMode',
    'macos' => 'build/macos/Build/Products/$nativeMode',
    'ios' => simulator ? 'build/ios/iphonesimulator' : 'build/ios/iphoneos',
    _ => 'build/linux/$arch/$mode/bundle',
  });
  if (!products.existsSync()) {
    throw FileSystemException('Expected build products at ${products.path}.');
  }

  // Archive the whole desktop bundle or the Apple application packages.
  final apple = platform == 'macos' || platform == 'ios';
  final entries = apple
      ? products
            .listSync(followLinks: false)
            .whereType<Directory>()
            .map(
              (entry) =>
                  entry.uri.pathSegments.where((part) => part.isNotEmpty).last,
            )
            .where((name) => name.endsWith('.app'))
            .toList()
      : ['.'];
  if (entries.isEmpty) {
    throw FileSystemException(
      'No application bundle found in ${products.path}.',
    );
  }

  final folder = simulator ? 'ios/simulator' : platform;
  final destination = _artifactFile(folder, '$artifactStem.tar.gz');
  destination.parent.createSync(recursive: true);
  final staging = destination.parent.createTempSync('.export-');
  final temporary = File.fromUri(staging.uri.resolve('artifact.tar.gz'));
  try {
    await _run('tar', [
      '-czf',
      temporary.absolute.path,
      '-C',
      products.path,
      ...entries,
    ]);
    return temporary.renameSync(destination.path);
  } finally {
    if (temporary.existsSync()) temporary.deleteSync();
    staging.deleteSync();
  }
}

/// Lets a staged Flutter workspace publish to the outer app's build directory.
File _artifactFile(String folder, String name) {
  final root = Directory(Platform.environment['APP_ARTIFACT_ROOT'] ?? 'build');
  return File.fromUri(root.uri.resolve('$folder/$name'));
}

/// Runs a host build command and reports a non-zero exit to the caller.
Future<void> _run(
  String executable,
  List<String> arguments, {
  bool runInShell = false,
}) async {
  final process = await Process.start(
    executable,
    arguments,
    runInShell: runInShell,
    mode: ProcessStartMode.inheritStdio,
  );
  final result = await process.exitCode;
  if (result != 0) {
    throw ProcessException(
      executable,
      arguments,
      '$executable failed ($result).',
      result,
    );
  }
}
