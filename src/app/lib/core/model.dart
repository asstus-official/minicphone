/// Phase of the single outbound call managed by the runtime.
enum CallPhase { idle, dialing, connected, ending }

/// Snapshot consumed by the UI and other call controls.
final class CallModel {
  const CallModel({
    this.phase = CallPhase.idle,
    this.callId = 0,
    this.target = '',
    this.failed = false,
  });

  final CallPhase phase;

  /// Monotonic identifier retained after a call ends to reject late events.
  final int callId;

  /// Dial string of the current call.
  final String target;

  /// Indicates that the last requested operation failed.
  final bool failed;

  bool get canEnd =>
      phase == CallPhase.dialing ||
      phase == CallPhase.connected ||
      (phase == CallPhase.ending && failed);
}

/// An intent or an engine outcome entering the reducer.
sealed class CallEvent {
  const CallEvent();
}

final class DialRequested extends CallEvent {
  const DialRequested(this.target);

  /// Destination entered by the user or supplied by an application control.
  final String target;
}

final class EndRequested extends CallEvent {
  const EndRequested();
}

/// Outcome correlated to an individual call.
final class CallCompleted extends CallEvent {
  const CallCompleted(this.callId, this.operation, {this.failed = false});

  final int callId;
  final CallOperation operation;
  final bool failed;
}

enum CallOperation { connect, end }

/// Work to execute outside the reducer.
typedef CallEffect = ({CallOperation operation, int callId, String target});

/// A new snapshot and an optional operation for the runtime.
typedef CallTransition = ({CallModel model, CallEffect? effect});
