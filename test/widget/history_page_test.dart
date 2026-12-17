import 'package:flutter_test/flutter_test.dart';
import 'package:installments/app/router.dart';
import 'package:installments/core/money/money.dart';
import 'package:installments/features/history/domain/history_entry.dart';

import '../helpers/fakes.dart';
import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

void main() {
  final entry = HistoryEntry(
    createdAt: fixedNow,
    input: input(cents: 250000, installments: 5),
    buyerTotal: const Money(250000),
    merchantNet: const Money(241275),
    regularInstallment: const Money(50000),
  );

  testWidgets('vazio explica o que aparece ali', (tester) async {
    await pumpApp(tester, testDependencies());
    await goTo(tester, AppRoutes.history);

    expect(find.textContaining('aparecem aqui'), findsOneWidget);
    expect(find.byTooltip('Limpar histórico'), findsNothing);
  });

  testWidgets('falha na leitura oferece nova tentativa', (tester) async {
    final repository = FakeHistoryRepository(fail: true);
    await pumpApp(tester, testDependencies(history: repository));
    await goTo(tester, AppRoutes.history);

    expect(find.textContaining('Não foi possível ler'), findsOneWidget);
    repository.fail = false;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('aparecem aqui'), findsOneWidget);
  });

  testWidgets('tocar numa simulação restaura o formulário', (tester) async {
    final repository = FakeHistoryRepository(entries: [entry]);
    await pumpApp(tester, testDependencies(history: repository));
    await goTo(tester, AppRoutes.history);

    expect(find.textContaining('em 5x'), findsOneWidget);
    await tester.tap(find.textContaining('em 5x'));
    await tester.pumpAndSettle();

    expect(find.text('Simular parcelamento'), findsOneWidget);
    expect(find.text('2.500,00'), findsOneWidget);
    expect(find.text('5x'), findsOneWidget);
  });

  testWidgets('limpar pede confirmação', (tester) async {
    final repository = FakeHistoryRepository(entries: [entry]);
    await pumpApp(tester, testDependencies(history: repository));
    await goTo(tester, AppRoutes.history);

    await tester.tap(find.byTooltip('Limpar histórico'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(repository.entries, hasLength(1));

    await tester.tap(find.byTooltip('Limpar histórico'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Limpar'));
    await tester.pumpAndSettle();
    expect(repository.entries, isEmpty);
    expect(find.textContaining('aparecem aqui'), findsOneWidget);
  });
}
