// This boundary uses the repository's *-adapter.dart naming convention.
// ignore_for_file: file_names

/// Provides outbound call operations to the application runtime.
abstract interface class VoipAdapter {
  /// Starts a call to [target] and completes when [callId] is connected.
  Future<void> connectCall(int callId, String target);

  /// Cancels or ends [callId] and completes after the engine releases it.
  Future<void> endCall(int callId);
}

/// Runs the demo lifecycle without contacting a SIP server.
final class SimulatedVoipAdapter implements VoipAdapter {
  const SimulatedVoipAdapter();

  /// Delay that makes the connecting state observable in the demo UI.
  static const _connectionDelay = Duration(milliseconds: 500);

  @override
  Future<void> connectCall(int callId, String target) =>
      Future<void>.delayed(_connectionDelay);

  @override
  Future<void> endCall(int callId) async {}
}
