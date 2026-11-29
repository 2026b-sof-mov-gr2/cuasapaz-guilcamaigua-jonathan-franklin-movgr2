import 'package:flutter_test/flutter_test.dart';

import 'package:epn_clubes/main.dart';

void main() {
  testWidgets('La app abre en la pantalla de Login', (tester) async {
    await tester.pumpWidget(const EpnClubesApp());
    await tester.pumpAndSettle();
    expect(find.text('EPN Clubes'), findsOneWidget);
    expect(find.text('Ingresar'), findsOneWidget);
  });
}
