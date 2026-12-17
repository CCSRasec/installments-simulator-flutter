import 'package:go_router/go_router.dart';
import 'package:installments/app/home_shell.dart';
import 'package:installments/features/fees/presentation/fees_page.dart';
import 'package:installments/features/history/presentation/history_page.dart';
import 'package:installments/features/simulation/domain/simulation_input.dart';
import 'package:installments/features/simulation/presentation/result_page.dart';
import 'package:installments/features/simulation/presentation/simulation_query.dart';
import 'package:installments/features/simulation/presentation/simulator_page.dart';

abstract final class AppRoutes {
  static const simulator = '/simular';
  static const result = '/simular/resultado';
  static const history = '/historico';
  static const fees = '/taxas';

  static String resultFor(SimulationInput input) => Uri(
    path: result,
    queryParameters: SimulationQuery.encode(input),
  ).toString();
}

GoRouter buildRouter() => GoRouter(
  initialLocation: AppRoutes.simulator,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => HomeShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.simulator,
              builder: (context, state) => const SimulatorPage(),
              routes: [
                GoRoute(
                  path: 'resultado',
                  builder: (context, state) => ResultPage(
                    input: SimulationQuery.decode(state.uri.queryParameters),
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.history,
              builder: (context, state) => const HistoryPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.fees,
              builder: (context, state) => const FeesPage(),
            ),
          ],
        ),
      ],
    ),
  ],
);
