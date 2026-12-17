import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:installments/app/dependencies.dart';
import 'package:installments/app/flavor.dart';
import 'package:installments/app/router.dart';
import 'package:installments/app/theme.dart';
import 'package:installments/features/fees/presentation/fee_table_cubit.dart';
import 'package:installments/features/history/presentation/history_cubit.dart';
import 'package:installments/features/simulation/presentation/simulator_cubit.dart';
import 'package:material_ui/material_ui.dart';

class InstallmentsApp extends StatefulWidget {
  const InstallmentsApp({required this.dependencies, super.key});

  final AppDependencies dependencies;

  @override
  State<InstallmentsApp> createState() => _InstallmentsAppState();
}

class _InstallmentsAppState extends State<InstallmentsApp> {
  late final GoRouter _router = buildRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deps = widget.dependencies;
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: deps),
        RepositoryProvider.value(value: deps.simulator),
        RepositoryProvider.value(value: deps.share),
      ],
      child: MultiBlocProvider(
        // Os cubits ficam acima do router: o formulário e o histórico
        // sobrevivem à troca de aba e à ida e volta do resultado.
        providers: [
          BlocProvider(
            create: (_) {
              final cubit = FeeTableCubit(deps.feeTables);
              unawaited(cubit.load());
              return cubit;
            },
          ),
          BlocProvider(
            create: (_) {
              final cubit = HistoryCubit(
                repository: deps.history,
                clock: deps.clock,
              );
              unawaited(cubit.load());
              return cubit;
            },
          ),
          BlocProvider(
            create: (_) =>
                SimulatorCubit(simulator: deps.simulator, clock: deps.clock),
          ),
        ],
        child: BlocListener<FeeTableCubit, FeeTableState>(
          listenWhen: (previous, current) => current is FeeTableReady,
          listener: (context, state) {
            if (state case FeeTableReady(:final table)) {
              context.read<SimulatorCubit>().feesChanged(table);
            }
          },
          child: MaterialApp.router(
            title: deps.flavor.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            locale: const Locale('pt', 'BR'),
            supportedLocales: const [Locale('pt', 'BR')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            routerConfig: _router,
            builder: (context, child) => switch (deps.flavor) {
              AppFlavor.dev => Banner(
                message: 'DEV',
                location: BannerLocation.topEnd,
                child: child,
              ),
              AppFlavor.prod => child!,
            },
          ),
        ),
      ),
    );
  }
}
