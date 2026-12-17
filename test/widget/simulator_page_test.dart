import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('sem valor: orienta e deixa o botão desabilitado', (
    tester,
  ) async {
    await pumpApp(tester, testDependencies());

    expect(find.textContaining('Digite o valor da venda'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.byKey(const Key('simulateButton')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('digitar o valor mostra o resumo', (tester) async {
    await pumpApp(tester, testDependencies());

    await tester.enterText(find.byKey(const Key('amountField')), '100000');
    await tester.pumpAndSettle();

    expect(find.text('Lojista recebe'), findsOneWidget);
    expect(find.textContaining('970,10'), findsOneWidget);
    expect(find.text('MDR (2,99%)'), findsOneWidget);
  });

  testWidgets('valor abaixo do mínimo mostra o motivo', (tester) async {
    await pumpApp(tester, testDependencies());

    await tester.enterText(find.byKey(const Key('amountField')), '50');
    await tester.pumpAndSettle();

    expect(find.textContaining('pelo menos'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.byKey(const Key('simulateButton')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('antecipar acrescenta a linha de desconto', (tester) async {
    await pumpApp(tester, testDependencies());
    await tester.enterText(find.byKey(const Key('amountField')), '100000');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Antecipar recebimento'));
    await tester.pumpAndSettle();

    expect(find.text('Antecipação'), findsOneWidget);
  });
}
