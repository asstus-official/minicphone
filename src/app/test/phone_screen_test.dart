import 'package:app_integrations/voip/voip-adapter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phone_client/main.dart';

void main() {
  testWidgets('the simulated call connects and returns to the dial screen', (
    tester,
  ) async {
    await tester.pumpWidget(const PhoneApp(adapter: SimulatedVoipAdapter()));
    await tester.enterText(find.byType(TextField), '1001');
    await tester.pump();
    await tester.tap(find.text('Call'));
    await tester.pump();
    expect(find.text('Calling…'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Connected'), findsOneWidget);
    await tester.tap(find.text('End call'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
  });
}
