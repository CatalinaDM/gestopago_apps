import 'package:flutter_test/flutter_test.dart';
import 'package:gestopago_web/main.dart';

void main() {
  testWidgets('Smoke test inicial web', (WidgetTester tester) async {
    await tester.pumpWidget(const GestoPagoWebApp());
    expect(find.byType(GestoPagoWebApp), findsOneWidget);
  });
}
