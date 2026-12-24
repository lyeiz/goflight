import 'package:flutter_test/flutter_test.dart';
import 'package:go_flight/main.dart';

void main() {
  testWidgets('Go Flight app renders splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const GoFlightApp());
    expect(find.text('Go Flight'), findsOneWidget);
  });
}
