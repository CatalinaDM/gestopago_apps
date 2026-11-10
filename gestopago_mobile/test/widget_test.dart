import 'package:flutter_test/flutter_test.dart';
import 'package:gestopago_mobile/main.dart';

void main() {
  testWidgets('Smoke test inicial de arranque', (WidgetTester tester) async {
    await tester.pumpWidget(const GestoPagoMobileApp());
    expect(find.byType(GestoPagoMobileApp), findsOneWidget);
  });
}
