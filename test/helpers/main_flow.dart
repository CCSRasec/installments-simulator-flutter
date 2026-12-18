import 'package:flutter_test/flutter_test.dart';
import 'package:installments/features/simulation/presentation/widgets/comparison_chart.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';
import 'pump_app.dart';

/// Fluxo principal, usado pelo teste de widget (headless) e pelo
/// integration_test (aparelho): simular, ver cronograma, comparar, achar no
/// histórico e restaurar.
Future<void> runMainFlow(WidgetTester tester) async {
  final history = FakeHistoryRepository();
  await pumpApp(tester, testDependencies(history: history));

  await tester.enterText(find.byKey(const Key('amountField')), '150000');
  await tester.pumpAndSettle();
  expect(find.text('1.500,00'), findsOneWidget);

  await tester.tap(find.byType(DropdownButtonFormField<int>));
  await tester.pumpAndSettle();
  await tester.tap(find.text('6x').last);
  await tester.pumpAndSettle();

  await tester.tap(find.text('Comprador paga'));
  await tester.pumpAndSettle();
  expect(find.text('6x'), findsOneWidget);
  expect(find.text('Juros ao comprador'), findsOneWidget);

  await tester.scrollUntilVisible(
    find.byKey(const Key('simulateButton')),
    200,
    scrollable: verticalList,
  );
  await tester.ensureVisible(find.byKey(const Key('simulateButton')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('simulateButton')));
  await tester.pumpAndSettle();

  expect(find.text('Resultado'), findsOneWidget);
  expect(find.text('Parcela 1/6'), findsOneWidget);
  expect(history.entries, hasLength(1));

  await tester.tap(find.text('Comparar 1x–12x'));
  await tester.pumpAndSettle();
  expect(find.byType(ComparisonChart), findsOneWidget);
  expect(find.text('1x'), findsOneWidget);

  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
  expect(find.text('Simular parcelamento'), findsOneWidget);

  await tester.tap(find.text('Histórico'));
  await tester.pumpAndSettle();
  expect(find.textContaining('em 6x'), findsOneWidget);

  await tester.tap(find.textContaining('em 6x'));
  await tester.pumpAndSettle();
  expect(find.text('Simular parcelamento'), findsOneWidget);
  await tester.scrollUntilVisible(
    find.byKey(const Key('amountField')),
    -200,
    scrollable: verticalList,
  );
  expect(find.text('1.500,00'), findsOneWidget);
}
