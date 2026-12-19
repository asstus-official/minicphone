import 'dart:async';

import 'package:app_integrations/voip/voip-adapter.dart';
import 'package:flutter/foundation.dart';

import '../core/call_reducer.dart';
import '../core/model.dart';

/// Runs adapter effects and exposes the current snapshot to Flutter.
final class CallRuntime extends ValueNotifier<CallModel> {
  CallRuntime(this._adapter) : super(const CallModel());

  final VoipAdapter _adapter;

  /// Prevents in-flight adapter work from publishing after app disposal.
  bool _disposed = false;

  /// Sends an intent or adapter outcome through the shared reducer.
  void dispatch(CallEvent event) {
    if (_disposed) return;
    final transition = reduceCall(value, event);
    value = transition.model;
    final effect = transition.effect;
    if (effect != null) unawaited(_execute(effect));
  }

  Future<void> _execute(CallEffect effect) async {
    try {
      switch (effect.operation) {
        case CallOperation.connect:
          await _adapter.connectCall(effect.callId, effect.target);
        case CallOperation.end:
          await _adapter.endCall(effect.callId);
      }
      dispatch(CallCompleted(effect.callId, effect.operation));
    } on Exception {
      dispatch(CallCompleted(effect.callId, effect.operation, failed: true));
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
