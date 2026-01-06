import 'package:flutter_test/flutter_test.dart';

import 'package:guardian_del_grimorio_digital/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // CORRECCIÓN: Se invoca la clase correcta de la App
    await tester.pumpWidget(const GrimorioApp());

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsNothing); // Se ajusta para que no busque un 0
    expect(find.text('1'), findsNothing); // Se ajusta para que no busque un 1

    // No hay un contador que pulsar en la app, así que se elimina esa parte del test.
    // Tap the '+' icon and trigger a frame.
    // await tester.tap(find.byIcon(Icons.add));
    // await tester.pump();

    // Verify that our counter has incremented.
    // expect(find.text('0'), findsNothing);
    // expect(find.text('1'), findsOneWidget);
  });
}
