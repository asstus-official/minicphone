# SDK và AVD Android chiếm ổ hệ thống Windows · Android SDK and AVDs consume the Windows system drive

| Tiếng Việt | English |
| --- | --- |
| Bài này ghi lại lần xử lý SDK và AVD trên ổ C trước khi tách môi trường Boot Camp. Để cài mới hiện tại, theo bố cục Windows và macOS trong [hướng dẫn Boot Camp](../../boot-camp-setup.md). | This article documents the SDK and AVD cleanup on C before the Boot Camp split. For a new installation, use the Windows and macOS layout in the [Boot Camp guide](../../boot-camp-setup.md). |
| Khi cài lại trên cùng MacBook, F được xác nhận là exFAT. Gradle báo `Cannot snapshot output property 'outputDirectory'` ở bước `:app:compileDebugJavaWithJavac` khi workspace nằm trên F. Sau khi chuyển riêng workspace Android và thư mục tạm của phiên build sang NTFS, CMake xuất APK debug x86_64 lên F và `apksigner` xác minh được chữ ký. Xem [cách nạp môi trường Windows](../../boot-camp-setup.md#n%E1%BA%A1p-m%C3%B4i-tr%C6%B0%E1%BB%9Dng-windows--load-the-windows-environment). | During the reinstall on the same MacBook, F was confirmed to be exFAT. Gradle reported `Cannot snapshot output property 'outputDirectory'` in `:app:compileDebugJavaWithJavac` with the workspace on F. Moving the Android workspace and build session temporary directory to NTFS let CMake export an x86_64 debug APK to F. `apksigner` verified the signature. See [how to load the Windows environment](../../boot-camp-setup.md#n%E1%BA%A1p-m%C3%B4i-tr%C6%B0%E1%BB%9Dng-windows--load-the-windows-environment). |

| Mục / Field | Tiếng Việt | English |
| --- | --- | --- |
| Hiện tượng / Symptoms | SDK, image Android và đĩa AVD nằm trên ổ C dù repo và cache build nằm trên F. Kiểm tra cả thư mục Android trong hồ sơ Windows và bất kỳ đường dẫn cũ nào còn trong biến môi trường. | The SDK, Android images, and AVD disks are on C even though the repository and build caches are on F. Check the Windows profile and any legacy locations referenced by environment variables. |
| Môi trường / Environment | MacBookPro11,3 chạy Windows 10 Pro x64, build 19045, Intel Core i7-4850HQ, RAM 16 GiB. WHPX khả dụng. AVD Pixel 5 dùng Google APIs Android 34 x86_64 với Emulator 37.3.10 và Platform-Tools 37.0.3. Khi chạy thử cấp 1.536 MiB RAM, 2 vCPU và phân vùng dữ liệu 6 GiB. Flutter 3.50.3, Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20, CMake 3.31.8 và Temurin 17.0.21.1. | MacBookPro11,3 running Windows 10 Pro x64 build 19045, Intel Core i7-4850HQ, 16 GiB RAM. WHPX is available. The Pixel 5 AVD uses a Google APIs Android 34 x86_64 image with Emulator 37.3.10 and Platform-Tools 37.0.3. The test uses 1,536 MiB RAM, two vCPUs, and a 6 GiB data partition. Flutter 3.50.3, Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20, CMake 3.31.8, and Temurin 17.0.21.1. |
| Chẩn đoán / Diagnosis | `ANDROID_HOME` trỏ tới SDK mặc định dưới `%LOCALAPPDATA%`. `ANDROID_SDK_HOME` cũ trỏ tới một thư mục khác trên C. Ngoài ra còn có AVD dưới hồ sơ người dùng. Chỉ đổi vị trí SDK sẽ chưa đổi được vị trí dữ liệu máy ảo. Dùng `avdmanager list avd` để đối chiếu đường dẫn thực tế. | `ANDROID_HOME` points to the default SDK under `%LOCALAPPDATA%`. A legacy `ANDROID_SDK_HOME` points to a second location on C. Another AVD lives under the user profile. Relocate the SDK and virtual-device data separately. Use `avdmanager list avd` to check the actual paths. |
| Trước khi dọn / Before cleanup | Dừng emulator, kiểm tra `adb devices` và dừng ADB server. Đối chiếu tên và đường dẫn AVD, dùng `avdmanager delete avd --name <name>` với từng AVD cần xóa. Liệt kê gói bằng `sdkmanager --list_installed` và gỡ đúng gói khỏi SDK cũ bằng `--sdk_root` và `--uninstall`. Cất cấu hình hoặc khóa cần giữ vào nơi riêng. | Stop the emulator, check `adb devices`, and stop the ADB server. Verify AVD names and paths, then run `avdmanager delete avd --name <name>` for each device to remove. List packages with `sdkmanager --list_installed` and uninstall the intended packages from the old SDK with `--sdk_root` and `--uninstall`. Preserve credentials or settings that need to survive in private storage. |
| Gói trùng / Duplicate package | SDK cũ báo `Observed package id 'build-tools;36.0.0' in inconsistent location` cho `36.0.0-2`. Sau lượt gỡ đầu, SDK Manager nhận bản trùng là gói còn lại. Liệt kê và gỡ lại gói đó rồi kiểm tra danh sách. | The old SDK reported `Observed package id 'build-tools;36.0.0' in inconsistent location` for `36.0.0-2`. After the first uninstall, SDK Manager listed the duplicate as the remaining package. List the installed packages, uninstall it, and verify the result. |
| Lỗi khi cài / Installation failure | Command-Line Tools 24 tải Android CLI thay thế, sau đó báo `Failed to move … .extract … Access is denied (os error 5)` trên F. Command-Line Tools 22.0 có thể chạy `sdkmanager` trực tiếp và đã nhận giấy phép SDK. Cài vào SDK root mới để công cụ nhận đúng bản đang dùng. | Command-Line Tools 24 downloads the replacement Android CLI and reports `Failed to move … .extract … Access is denied (os error 5)` on F. Command-Line Tools 22.0 runs `sdkmanager` directly and accepted the SDK licenses. Install it into a separate SDK root so tools find the intended version. |
| Phòng tái diễn / Prevention | Đặt riêng các đường dẫn SDK, dữ liệu người dùng, dữ liệu giả lập và thư mục AVD. Gỡ giá trị cũ của `ANDROID_SDK_HOME` ở cấp người dùng. Trước build kiểm vị trí `adb` và SDK. Khi kiểm thử, xác minh đường dẫn AVD và đợi Android boot xong. | Configure SDK, user data, emulator data, and AVD paths independently. Clear the old user-level `ANDROID_SDK_HOME`. Verify the resolved `adb` and SDK paths before building. Check the AVD path and wait for Android to finish booting before testing. |
| Bài liên quan / Related articles | [ADB thấy máy ảo trước khi Android boot xong](android-adb-before-boot-completed.md) hướng dẫn xác minh AVD đã boot và xử lý khi ADB báo `device` quá sớm. | [ADB lists the emulator before Android finishes booting](android-adb-before-boot-completed.md) explains how to verify the guest is ready when ADB reports `device` early. |

## Tải gói bằng CLI · Download the packages from the CLI

```powershell
$toolchains = 'F:/github/asstus/.toolchains'
$android = "$toolchains/android"
$downloadDir = "$android/downloads"
New-Item -ItemType Directory -Force -Path $downloadDir | Out-Null

$androidZip = "$downloadDir/commandlinetools-win-15859902_latest.zip"
curl.exe --fail --location --output $androidZip 'https://dl.google.com/android/repository/commandlinetools-win-15859902_latest.zip'
if ($LASTEXITCODE -ne 0 -or (Get-FileHash -LiteralPath $androidZip -Algorithm SHA1).Hash -ne 'b9862337a13e2809a5159dc3a08d058091bd59f6') {
  throw 'Android command-line tools download or checksum failed'
}

$jdkArchive = 'OpenJDK17U-jdk_x64_windows_hotspot_17.0.21.1_2.zip'
gh release download 'jdk-17.0.21.1+2' --repo adoptium/temurin17-binaries --pattern $jdkArchive --dir $downloadDir
$jdkZip = "$downloadDir/$jdkArchive"
if ($LASTEXITCODE -ne 0 -or (Get-FileHash -LiteralPath $jdkZip -Algorithm SHA256).Hash -ne 'eafba0944f777abdc74d5aad16049c9b5a1275b6ce99e2939ba9f7f3e6f08c87') {
  throw 'JDK download or checksum failed'
}

Expand-Archive -LiteralPath $jdkZip -DestinationPath "$android/java"
$staging = "$downloadDir/android-command-line-22"
Expand-Archive -LiteralPath $androidZip -DestinationPath $staging
$target = "$android/sdk-22/cmdline-tools/latest"
New-Item -ItemType Directory -Force -Path $target | Out-Null
Get-ChildItem -LiteralPath "$staging/cmdline-tools" -Force |
  ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $target -Recurse }
```

## Cài lại trên ổ dữ liệu · Reinstall on the data drive

Dùng Flutter SDK và CMake đã cài trên ổ dữ liệu. Ví dụ dưới đây dùng bố cục của máy kiểm chứng. Đổi `$toolchains` theo máy đang dùng.

Use Flutter and CMake already installed on the data drive. The commands use the verified workstation layout. Adjust `$toolchains` for your machine.

| Bước / Step | Tiếng Việt | English |
| --- | --- | --- |
| 1 | Tải Android [Command-Line Tools 22.0](https://dl.google.com/android/repository/commandlinetools-win-15859902_latest.zip) và [Temurin 17 cho Windows x64](https://github.com/adoptium/temurin17-binaries/releases/tag/jdk-17.0.21.1%2B2). Kiểm checksum từ [Google](https://dl.google.com/android/repository/repository2-1.xml) và bản phát hành Temurin. Giải nén JDK dưới `android/java/`. Giải nén gói Android vào thư mục tạm trên F rồi sao chép nội dung `cmdline-tools` vào `android/sdk-22/cmdline-tools/latest/` sao cho `bin/sdkmanager.bat` nằm ngay dưới `latest/`. | Download the pinned Android and Temurin archives. Verify the vendor checksums. Extract JDK under `android/java/`. Extract the Android archive into a staging directory on F, then copy the contents of `cmdline-tools` to `android/sdk-22/cmdline-tools/latest/` so `bin/sdkmanager.bat` is directly under `latest/`. |
| 2 | Thiết lập biến cho phiên PowerShell. Các biến Android định vị SDK và dữ liệu AVD. `GRADLE_USER_HOME`, `PUB_CACHE` và `TEMP` giữ cache và tệp tạm trên F. Dùng JDK 17 riêng cho Android. | Set the PowerShell session variables. The Android variables locate the SDK and virtual-device data. `GRADLE_USER_HOME`, `PUB_CACHE`, and `TEMP` keep caches and temporary files on F. Use the dedicated JDK 17 for Android. |
| 3 | Đọc và chấp nhận license, cài SDK theo lệnh bên dưới. API 36 dùng để biên dịch. Image API 34 x86_64 dùng để chạy thử. | Review and accept the licenses, then install the packages below. API 36 is the compile SDK. The x86_64 API 34 image runs the test app. |

```powershell
$toolchains = 'F:/github/asstus/.toolchains'
$android = "$toolchains/android"
$env:ANDROID_HOME = "$android/sdk-22"
$env:ANDROID_USER_HOME = "$android/user"
$env:ANDROID_EMULATOR_HOME = $env:ANDROID_USER_HOME
$env:ANDROID_AVD_HOME = "$android/avd"
Remove-Item Env:ANDROID_SDK_HOME -ErrorAction SilentlyContinue
$env:JAVA_HOME = "$android/java/jdk-17.0.21.1+2"
$env:GRADLE_USER_HOME = "$toolchains/gradle"
$env:PUB_CACHE = "$toolchains/pub-windows"
$env:TEMP = "$android/tmp"
$env:TMP = $env:TEMP
New-Item -ItemType Directory -Force -Path $env:ANDROID_USER_HOME,$env:ANDROID_AVD_HOME,$env:TEMP | Out-Null

$manager = "$env:ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager.bat"
& $manager "--sdk_root=$env:ANDROID_HOME" --licenses
& $manager "--sdk_root=$env:ANDROID_HOME" --install 'platform-tools' 'platforms;android-36' 'build-tools;36.0.0' 'ndk;28.2.13676358' 'emulator' 'system-images;android-34;google_apis;x86_64'
& $manager "--sdk_root=$env:ANDROID_HOME" --list_installed
```

| Tiếng Việt | English |
| --- | --- |
| Trên máy đã kiểm chứng, các biến Android, `GRADLE_USER_HOME` và `PUB_CACHE` được lưu ở cấp người dùng. Trong terminal đã mở từ trước, chạy lại đoạn trên để nạp đường dẫn mới cho phiên. Giá trị `TEMP` và `TMP` chỉ áp dụng trong phiên. | On the verified workstation, the Android variables, `GRADLE_USER_HOME`, and `PUB_CACHE` are set at user scope. In an already open terminal, rerun the block above to load the new paths for the session. `TEMP` and `TMP` apply only to that session. |
| Kiểm tra `PATH` ở cả cấp người dùng và hệ thống. Mục `C:\Android` ở cấp hệ thống cần quyền quản trị để bỏ. Các tệp ở đường dẫn này đã được dọn khỏi C trong lượt xử lý này. | Check both user and machine `PATH`. Removing the machine-level `C:\Android` entry requires an administrator. The files formerly at that path were cleared from C during this reset. |

[Biến môi trường Android · Android environment variables](https://developer.android.com/tools/variables) · [SDK Manager](https://developer.android.com/tools/sdkmanager)

## SDK Manager dừng ở Build-Tools · SDK Manager stops at Build-Tools

| Tiếng Việt | English |
| --- | --- |
| SDK Manager 22.0 cài được emulator, image và NDK trên F, sau đó báo `Unable to delete directory …/unzip/android-16/lib after 10 attempts` ở lượt cài Build-Tools. Cài lại riêng Platform-Tools và SDK Platform bằng SDK Manager. Với Build-Tools, tải gói Windows từ Google, đối chiếu checksum của catalog rồi sao chép nội dung thư mục gói. SDK Manager nhận phiên bản từ `source.properties`. | SDK Manager 22.0 installed the emulator, system image, and NDK on F, then reported `Unable to delete directory …/unzip/android-16/lib after 10 attempts` during Build-Tools installation. Install Platform-Tools and the SDK Platform separately. For Build-Tools, download the Windows archive from Google, verify the catalog checksum, and copy the contents of the package folder. SDK Manager identifies the version from `source.properties`. |

```powershell
& $manager "--sdk_root=$env:ANDROID_HOME" --install 'platform-tools' 'platforms;android-36'
$buildToolsZip = "$android/downloads/build-tools_r36_windows.zip"
curl.exe --fail --location --output $buildToolsZip 'https://dl.google.com/android/repository/build-tools_r36_windows.zip'
if ($LASTEXITCODE -ne 0 -or (Get-FileHash -LiteralPath $buildToolsZip -Algorithm SHA1).Hash -ne 'f16ccffd34de8790dede813a6c7d8e2c11a27b50') {
  throw 'Build-Tools download or checksum failed'
}
$stage = "$android/downloads/build-tools-36-stage"
Expand-Archive -LiteralPath $buildToolsZip -DestinationPath $stage
$target = "$env:ANDROID_HOME/build-tools/36.0.0"
New-Item -ItemType Directory -Force -Path $target | Out-Null
Get-ChildItem -LiteralPath "$stage/android-16" -Force |
  ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $target -Recurse -Force }
& $manager "--sdk_root=$env:ANDROID_HOME" --list_installed
```

## Build rồi chạy AVD · Build, then run the AVD

| Tiếng Việt | English |
| --- | --- |
| Chạy từ gốc repo. Dùng workspace Android mới để build lại từ nguồn. Kiểm `sdk.dir` trong `local.properties` của workspace phải trỏ về F. Sau khi APK đã tạo, khởi động emulator để giới hạn mức dùng RAM đồng thời. | Run from the repository root. Use a fresh Android workspace to rebuild from source. Check that the workspace `local.properties` has an `sdk.dir` on F. Start the emulator after creating the APK to limit concurrent memory use. |

```powershell
$flutter = "$toolchains/flutter/bin/flutter.bat"
& $flutter config --android-sdk "$env:ANDROID_HOME" --jdk-dir "$env:JAVA_HOME"
& $flutter doctor -v
$avdManager = "$env:ANDROID_HOME/cmdline-tools/latest/bin/avdmanager.bat"
$emulator = "$env:ANDROID_HOME/emulator/emulator.exe"
& $emulator -accel-check
'no' | & $avdManager create avd --name app_api34 --package 'system-images;android-34;google_apis;x86_64' --device pixel_5
& $avdManager list avd

$cmake = "$toolchains/cmake-3.31.8-windows-x86_64/bin/cmake.exe"
$dart = "$toolchains/flutter/bin/cache/dart-sdk/bin/dart.exe"
$buildRoot = "$(Get-Location)/src/app/build/workspaces/android-sdk-reset".Replace('\','/')
& $cmake -DAPP_PLATFORM=android "-DAPP_WORKSPACES_DIR=$buildRoot" "-DAPP_DART_EXECUTABLE=$dart" "-DAPP_FLUTTER_OPTIONS=--target-platform=android-x64" -P src/app/tooling/cmake/build.cmake
Select-String -LiteralPath "$buildRoot/android/android/local.properties" -Pattern '^sdk.dir='
& "$env:ANDROID_HOME/build-tools/36.0.0/apksigner.bat" verify --verbose '<apk-path>'
```

| Tiếng Việt | English |
| --- | --- |
| Nếu Gradle báo `Cannot snapshot output property 'outputDirectory'` tại `:app:compileDebugJavaWithJavac`, chạy task riêng trong runner do CMake chuẩn bị với `--stacktrace`. Trong lần cài này, task chạy lại thành công. Nếu nó tiếp tục lỗi, dùng phần `Caused by` của stack trace để chẩn đoán. | If Gradle reports `Cannot snapshot output property 'outputDirectory'` at `:app:compileDebugJavaWithJavac`, rerun the task in the runner prepared by CMake with `--stacktrace`. The isolated task succeeded on retry during this reset. If it fails again, diagnose the underlying `Caused by` error in the stack trace. |

```powershell
Push-Location "$buildRoot/android/android"
try {
  & .\gradlew.bat ':app:compileDebugJavaWithJavac' '-Ptarget-platform=android-x64' --stacktrace --console=plain
} finally {
  Pop-Location
}
```

| Tiếng Việt | English |
| --- | --- |
| Mở AVD `app_api34` sau khi nhận được đường dẫn APK. Chạy `adb devices` và đợi `sys.boot_completed` trả về `1`. Dùng đúng serial và APK vừa build ở lệnh kiểm thử. | Launch the `app_api34` AVD after the APK path is available. Run `adb devices` and wait for `sys.boot_completed` to return `1`. Use the actual serial and freshly built APK in the test command. |

```powershell
& $emulator -avd app_api34 -no-snapshot -gpu swiftshader -memory 1536 -cores 2
# Keep the emulator running and run the commands below from a second terminal.
& "$env:ANDROID_HOME/platform-tools/adb.exe" devices
& "$env:ANDROID_HOME/platform-tools/adb.exe" -s '<serial>' shell getprop sys.boot_completed
if (!(Test-Path -LiteralPath "$buildRoot/android/.dart_tool/package_config.json")) {
  Push-Location "$buildRoot/android"
  try {
    & $flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'Flutter package setup failed in the Android workspace' }
  } finally {
    Pop-Location
  }
}
& $cmake -DAPP_PLATFORM=android -DAPP_TEST=ON "-DAPP_ANDROID_EMULATOR=<serial>" "-DAPP_ANDROID_APK=<apk-path>" "-DAPP_WORKSPACES_DIR=$buildRoot" "-DAPP_DART_EXECUTABLE=$dart" -P src/app/tooling/cmake/build.cmake
```

## Thiếu dung lượng khi boot lần đầu · Insufficient space on first boot

| Tiếng Việt | English |
| --- | --- |
| Nếu log báo `Not enough space to create userdata partition`, kiểm tra dung lượng trống trên ổ chứa `ANDROID_AVD_HOME`. Lần chạy này kiểm tra chung báo đạt, nhưng cấu hình mặc định 10 GiB yêu cầu khoảng 12 GiB trống để tạo phân vùng. Giá trị 3 GiB vẫn yêu cầu khoảng 7,2 GiB vì emulator áp mức tối thiểu 6 GiB cho image API 34. | If the log reports `Not enough space to create userdata partition`, check free space on the `ANDROID_AVD_HOME` volume. The general check passed in this run, but a 10 GiB default partition required about 12 GiB of free space. Setting 3 GiB still required about 7.2 GiB because the emulator enforces a 6 GiB minimum for the API 34 image. |
| Dùng `disk.dataPartition.size=6G` trong `config.ini` của AVD mới. Giải phóng dung lượng bằng cách dọn các gói tải đã kiểm checksum và các đầu ra có thể tạo lại. Trong lần này, `flutter clean` chạy ở hai workspace Android do CMake tạo, còn APK CMake đã xuất trong `src/app/build/android/` được giữ và đối chiếu SHA-256. Ổ F đạt 7,75 GiB trống trước lượt boot lại. | Use `disk.dataPartition.size=6G` in the fresh AVD's `config.ini`. Reclaim space from verified installer downloads and reproducible outputs. In this reset, `flutter clean` ran only inside the two CMake-generated Android workspaces. The exported APK in `src/app/build/android/` was retained and verified by SHA-256. F had 7.75 GiB free before the next boot attempt. |
| ADB trên Windows có thể tạo lại `.android` trong hồ sơ người dùng để giữ khóa ADB. Trong lần này thư mục chỉ có vài KB khóa và thiết lập analytics. Dùng đường dẫn SDK, image và ổ đĩa AVD để xác minh phần cài đặt lớn đang ở F. | Windows ADB can recreate `.android` in the user profile for ADB keys. In this reset the folder contained a few kilobytes of keys and analytics settings. Verify the SDK, system image, and AVD disk paths to confirm the large installation files are on F. |

[Kiểm tra dung lượng AVD trong mã nguồn emulator · Emulator disk-space check](https://android.googlesource.com/platform/external/qemu/+/emu-master-dev/android-qemu2-glue/main.cpp) · [Đường dẫn hồ sơ trên Windows trong ADB · ADB's Windows profile location](https://android.googlesource.com/platform/packages/modules/adb/+/8d38c4db9e4172fc5f1daec8e8ef761c47d28bc3/adb_utils.cpp)

[Quản lý AVD qua CLI · AVD Manager](https://developer.android.com/tools/avdmanager) · [Tăng tốc bằng WHPX · WHPX acceleration](https://developer.android.com/studio/run/emulator-acceleration)

## Kiểm chứng · Verification

| Tiếng Việt | English |
| --- | --- |
| `flutter doctor -v` nhận SDK 36.0.0 và Temurin trên F cùng toàn bộ giấy phép. CMake build APK debug x86_64 từ workspace mới. `local.properties` trỏ về F và `apksigner verify` xác nhận chữ ký hợp lệ. | `flutter doctor -v` recognized SDK 36.0.0 and Temurin on F and confirmed the Android licenses. CMake built the x86_64 debug APK in a fresh workspace. `local.properties` pointed to F and `apksigner verify` accepted the signature. |
| AVD mới mất khoảng tám phút ở lượt boot đầu. Android báo `sys.boot_completed=1` rồi APK lên foreground. Phiên CMake sau khi chuẩn bị package config ghi đủ Dart entry, call runtime và first frame, sau đó thoát với mã `0`. | The new AVD took about eight minutes on its first boot. Android reported `sys.boot_completed=1` and the APK reached the foreground. After preparing the package config, the CMake session recorded Dart entry, call runtime, and the first frame, then exited with code `0`. |
| Sau khi dọn workspace Android, lần chạy APK có thể báo `Could not determine run package name` nếu Flutter lấy package config ở gốc app. Chạy `flutter pub get` trong workspace Android đã tạo trước khi chạy lại lệnh CMake. | After cleaning the Android workspace, a prebuilt APK run may report `Could not determine run package name` if Flutter resolves the app root's package config. Run `flutter pub get` inside the staged Android workspace before retrying the CMake command. |
