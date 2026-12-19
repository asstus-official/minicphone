import 'package:flutter_test/flutter_test.dart';
import 'package:phone_client/core/call_reducer.dart';
import 'package:phone_client/core/model.dart';

void main() {
  test('a canceled call cannot connect a later call', () {
    final first = reduceCall(const CallModel(), const DialRequested('1001'));
    final canceling = reduceCall(first.model, const EndRequested());
    final canceled = reduceCall(
      canceling.model,
      CallCompleted(first.model.callId, CallOperation.end),
    );
    final second = reduceCall(canceled.model, const DialRequested('1002'));
    final late = reduceCall(
      second.model,
      CallCompleted(first.model.callId, CallOperation.connect),
    );

    expect(late.model, same(second.model));
    expect(late.model.phase, CallPhase.dialing);
    expect(late.model.target, '1002');
  });
}
