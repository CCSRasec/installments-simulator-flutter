import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:installments/app/app.dart';
import 'package:installments/app/dependencies.dart';
import 'package:installments/app/flavor.dart';
import 'package:installments/core/time/clock.dart';
import 'package:installments/features/fees/domain/fee_table_repository.dart';
import 'package:installments/features/history/domain/history_repository.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';
import 'fixtures.dart';

AppDependencies testDependencies({
  FeeTableRepository? feeTables,
  HistoryRepository? history,
  FakeNativeShare? share,
  Clock clock = fixedClock,
  AppFlavor flavor = AppFlavor.prod,
}) => AppDependencies(
  flavor: flavor,
  feeTables: feeTables ?? FakeFeeTableRepository(),
  history: history ?? FakeHistoryRepository(),
  share: share ?? FakeNativeShare(),
  clock: clock,
);

/// Tela de celular comum (390 × 844 pontos), em vez do 800 × 600 padrão.
void usePhoneScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1170, 2532)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> pumpApp(WidgetTester tester, AppDependencies dependencies) async {
  usePhoneScreen(tester);
  await initializeDateFormatting('pt_BR');
  await tester.pumpWidget(InstallmentsApp(dependencies: dependencies));
  await tester.pumpAndSettle();
}

/// Navega pelo router do app, como um deep link.
Future<void> goTo(WidgetTester tester, String location) async {
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go(location);
  await tester.pumpAndSettle();
}

/// Primeira lista vertical da tela (o `TabBarView` também é um `Scrollable`).
Finder get verticalList => find
    .byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    )
    .first;
