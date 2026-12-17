import 'package:flutter_test/flutter_test.dart';
import 'package:installments/app/router.dart';
import 'package:installments/core/money/basis_points.dart';
import 'package:installments/features/fees/domain/fee_table.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

void main() {
  Future<void> save(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.byKey(const Key('saveFees')),
      200,
      scrollable: verticalList,
    );
    await tester.tap(find.byKey(const Key('saveFees')));
    await tester.pumpAndSettle();
  }

  testWidgets('mostra a tabela atual', (tester) async {
    await pumpApp(tester, testDependencies());
    await goTo(tester, AppRoutes.fees);

    expect(find.text('2,99'), findsNWidgets(2));
    expect(find.text('3,49'), findsOneWidget);
  });

  testWidgets('salvar grava e o simulador passa a usar a taxa nova', (
    tester,
  ) async {
    final repository = FakeFeeTableRepository();
    await pumpApp(tester, testDependencies(feeTables: repository));
    await goTo(tester, AppRoutes.fees);

    await tester.enterText(find.byKey(const Key('fee-mdrOneShot')), '1,5');
    await save(tester);

    expect(repository.table.mdrOneShot, const BasisPoints(150));
    expect(find.text('Taxas salvas'), findsOneWidget);

    await goTo(tester, AppRoutes.simulator);
    await tester.enterText(find.byKey(const Key('amountField')), '100000');
    await tester.pumpAndSettle();
    expect(find.text('MDR (1,50%)'), findsOneWidget);
  });

  testWidgets('valor inválido ou acima do teto não salva', (tester) async {
    final repository = FakeFeeTableRepository();
    await pumpApp(tester, testDependencies(feeTables: repository));
    await goTo(tester, AppRoutes.fees);

    await tester.enterText(find.byKey(const Key('fee-mdrOneShot')), 'abc');
    await tester.enterText(
      find.byKey(const Key('fee-anticipationMonthly')),
      '9',
    );
    await save(tester);

    expect(find.textContaining('Use um percentual'), findsOneWidget);
    expect(find.text('Máximo de 8,00%'), findsOneWidget);
    expect(repository.saves, 0);
  });

  testWidgets('falha ao salvar avisa', (tester) async {
    final repository = FakeFeeTableRepository();
    await pumpApp(tester, testDependencies(feeTables: repository));
    await goTo(tester, AppRoutes.fees);
    repository.fail = true;

    await save(tester);

    expect(find.text('Não foi possível salvar as taxas'), findsOneWidget);
  });

  testWidgets('restaurar volta aos valores de exemplo', (tester) async {
    final repository = FakeFeeTableRepository(
      table: FeeTable.standard.copyWith(mdrOneShot: const BasisPoints(100)),
    );
    await pumpApp(tester, testDependencies(feeTables: repository));
    await goTo(tester, AppRoutes.fees);
    expect(find.text('1,00'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Restaurar valores de exemplo'),
      200,
      scrollable: verticalList,
    );
    await tester.tap(find.text('Restaurar valores de exemplo'));
    await tester.pumpAndSettle();

    expect(repository.table, FeeTable.standard);
    await tester.scrollUntilVisible(
      find.byKey(const Key('fee-mdrOneShot')),
      -200,
      scrollable: verticalList,
    );
    expect(find.text('1,00'), findsNothing);
  });
}
