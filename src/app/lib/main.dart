import 'package:app_integrations/voip/voip-adapter.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'runtime/call_runtime.dart';
import 'ui/phone_screen.dart';

/// Product name injected by the build, with a reusable default.
const appDisplayName = String.fromEnvironment(
  'APP_DISPLAY_NAME',
  defaultValue: 'Phone',
);

void main() {
  if (kDebugMode) {
    debugPrint('[startup] Dart entry');
    WidgetsFlutterBinding.ensureInitialized().addPostFrameCallback((_) {
      debugPrint('[startup] First Flutter frame');
    });
  }
  runApp(const PhoneApp(adapter: SimulatedVoipAdapter()));
}

/// Owns the runtime for one app instance.
class PhoneApp extends StatefulWidget {
  const PhoneApp({super.key, required this.adapter});

  final VoipAdapter adapter;

  @override
  State<PhoneApp> createState() => _PhoneAppState();
}

class _PhoneAppState extends State<PhoneApp> {
  late final CallRuntime _runtime;

  @override
  void initState() {
    super.initState();
    _runtime = CallRuntime(widget.adapter);
    if (kDebugMode) debugPrint('[startup] Call runtime initialized');
  }

  @override
  void dispose() {
    _runtime.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: appDisplayName,
    theme: ThemeData(colorSchemeSeed: Colors.indigo),
    home: PhoneScreen(title: appDisplayName, runtime: _runtime),
  );
}
