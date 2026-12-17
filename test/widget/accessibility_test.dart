import 'package:flutter_test/flutter_test.dart';
import 'package:installments/app/app.dart';
import 'package:installments/app/router.dart';
import 'package:installments/features/fees/domain/fee_table.dart';
import 'package:installments/features/history/domain/history_entry.dart';
import 'package:installments/features/simulation/domain/interest_payer.dart';
import 'package:installments/features/simulation/domain/simulation_result.dart';
import 'package:installments/features/simulation/domain/simulator.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';
import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

void main() {
  final resultLocation = AppRoutes.resultFor(
    input(installments: 12, payer: InterestPayer.buyer, anticipate: true),
  );
  final result = (const Simulator().simulate(
    input: input(installments: 12),
    fees: FeeTable.standard,
    saleDate: saleDate,
  ) as Simulated).result;

  Future<void> pumpScaled(
    WidgetTester tester, {
    double scale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    usePhoneScreen(tester);
    tester.platformDispatcher
      ..textScaleFactorTestValue = scale
      ..platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await initializeDateFormatting('pt_BR');
    await tester.pumpWidget(
      InstallmentsApp(
        dependencies: testDependencies(
          history: FakeHistoryRepository(
            entries: [HistoryEntry.fromResult(result, fixedNow)],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> fillAmount(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('amountField')), '100000');
    await tester.pumpAndSettle();
  }

  for (final location in [
    AppRoutes.simulator,
    AppRoutes.history,
    AppRoutes.fees,
  ]) {
    testWidgets('fonte 2× sem overflow em $location', (tester) async {
      await pumpScaled(tester, scale: 2);
      await goTo(tester, location);
      if (location == AppRoutes.simulator) await fillAmount(tester);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('fonte 2× sem overflow no resultado e na comparação', (
    tester,
  ) async {
    await pumpScaled(tester, scale: 2);
    await goTo(tester, resultLocation);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Comparar 1x–12x'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  for (final brightness in Brightness.values) {
    testWidgets('contraste e área de toque no tema ${brightness.name}', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpScaled(tester, brightness: brightness);
      await fillAmount(tester);

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  }

  testWidgets('tema escuro é aplicado quando o sistema pede', (tester) async {
    await pumpScaled(tester, brightness: Brightness.dark);
    final context = tester.element(find.text('Simular parcelamento'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('gráfico tem descrição para leitor de tela', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScaled(tester);
    await goTo(tester, resultLocation);
    await tester.tap(find.text('Comparar 1x–12x'));
    await tester.pumpAndSettle();

    expect(
      find.bySemanticsLabel(RegExp('Lojista recebe mais em')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('linha de valor é lida como uma frase', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScaled(tester);
    await fillAmount(tester);

    expect(
      find.bySemanticsLabel(RegExp(r'Lojista recebe\s+R\$')),
      findsOneWidget,
    );
    handle.dispose();
  });

  test('result de apoio é válido', () {
    expect(result, isA<SimulationResult>());
  });
}
