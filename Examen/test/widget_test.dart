import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:epn_clubes/main.dart';

void main() {
  testWidgets('Login valida el correo institucional', (tester) async {
    await tester.pumpWidget(const EpnClubesApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'alguien@gmail.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'clave123');
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();
    expect(find.text('Usa tu correo @epn.edu.ec'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'estudiante@epn.edu.ec');
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();
    expect(find.text('Club de Robótica'), findsOneWidget);
  });
}
