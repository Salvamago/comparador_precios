import 'package:flutter_test/flutter_test.dart';
import 'package:comparador_precios/main.dart';

void main() {
  testWidgets('Verificar que la app cargue', (WidgetTester tester) async {
    // Levanta la app
    await tester.pumpWidget(const ComparadorScreen());

    // Verifica que al menos aparezca el título en la barra superior
    expect(find.text('Comparador de Precios'), findsOneWidget);
  });
}
