import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:installments/app/router.dart';
import 'package:installments/features/simulation/domain/interest_payer.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';
import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

void main() {
  final location = AppRoutes.resultFor(
    input(installments: 3, payer: InterestPayer.buyer, anticipate: true),
  );

  testWidgets('link inválido mostra aviso e volta para o simulador', (
    tester,
  ) async {
    await pumpApp(tester, testDependencies());
    await goTo(tester, '${AppRoutes.result}?valor=abc');

    expect(find.textContaining('não descreve uma simulação'), findsOneWidget);
    await tester.tap(find.text('Nova simulação'));
    await tester.pumpAndSettle();
    expect(find.text('Simular parcelamento'), findsOneWidget);
  });

  testWidgets('deep link abre o cronograma antecipado', (tester) async {
    await pumpApp(tester, testDependencies());
    await goTo(tester, location);

    expect(
      find.textContaining('Recebimento antecipado em 16/01/2026'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Parcela 3/3'),
      200,
      scrollable: verticalList,
    );
    expect(find.text('Parcela 3/3'), findsOneWidget);
  });

  testWidgets('compartilhar usa a folha nativa', (tester) async {
    final share = FakeNativeShare();
    await pumpApp(tester, testDependencies(share: share));
    await goTo(tester, location);

    await tester.tap(find.byTooltip('Compartilhar com o comprador'));
    await tester.pumpAndSettle();

    expect(share.shared.single, contains('Total a pagar'));
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('sem folha nativa, copia o texto e avisa', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpApp(
      tester,
      testDependencies(share: FakeNativeShare(opens: false)),
    );
    await goTo(tester, location);

    await tester.tap(find.byTooltip('Compartilhar com o comprador'));
    await tester.pumpAndSettle();

    expect(copied, contains('Total a pagar'));
    expect(find.textContaining('Resumo copiado'), findsOneWidget);
  });

  testWidgets('aba de comparação marca a opção escolhida', (tester) async {
    await pumpApp(tester, testDependencies());
    await goTo(tester, location);

    await tester.tap(find.text('Comparar 1x–12x'));
    await tester.pumpAndSettle();

    Finder selectedAncestorOf(String text) => find.ancestor(
      of: find.text(text),
      matching: find.byWidgetPredicate(
        (w) => w is Semantics && (w.properties.selected ?? false),
      ),
    );
    expect(selectedAncestorOf('3x'), findsOneWidget);
    expect(selectedAncestorOf('2x'), findsNothing);
    expect(find.textContaining('Total do comprador'), findsWidgets);
  });
}
