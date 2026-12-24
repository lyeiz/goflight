import 'package:flutter_test/flutter_test.dart';
import 'package:go_flight/main.dart';

void main() {
  testWidgets('Go Flight app launches splash and transitions to Login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const GoFlightApp());
    expect(find.text('Go Flight'), findsOneWidget);

    // Advance past splash delay so no pending timer remains
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
  });
}
