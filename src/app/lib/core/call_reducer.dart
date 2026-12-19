import 'model.dart';

/// Applies one call event and returns the next snapshot and optional operation.
CallTransition reduceCall(CallModel model, CallEvent event) {
  switch (event) {
    case DialRequested(:final target) when model.phase == CallPhase.idle:
      final destination = target.trim();
      if (destination.isEmpty) {
        return (model: model, effect: null);
      }
      final callId = model.callId + 1;
      return (
        model: CallModel(
          phase: CallPhase.dialing,
          callId: callId,
          target: destination,
        ),
        effect: (
          operation: CallOperation.connect,
          callId: callId,
          target: destination,
        ),
      );
    case EndRequested() when model.canEnd:
      return (
        model: CallModel(
          phase: CallPhase.ending,
          callId: model.callId,
          target: model.target,
        ),
        effect: (
          operation: CallOperation.end,
          callId: model.callId,
          target: model.target,
        ),
      );
    case CallCompleted(
          :final callId,
          operation: CallOperation.connect,
          :final failed,
        )
        when model.callId == callId && model.phase == CallPhase.dialing:
      return (
        model: failed
            ? CallModel(callId: callId, failed: true)
            : CallModel(
                phase: CallPhase.connected,
                callId: callId,
                target: model.target,
              ),
        effect: null,
      );
    case CallCompleted(
          :final callId,
          operation: CallOperation.end,
          :final failed,
        )
        when model.callId == callId && model.phase == CallPhase.ending:
      return (
        model: failed
            ? CallModel(
                phase: CallPhase.ending,
                callId: callId,
                target: model.target,
                failed: true,
              )
            : CallModel(callId: callId),
        effect: null,
      );
    default:
      return (model: model, effect: null);
  }
}
