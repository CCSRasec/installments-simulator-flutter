import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:installments/app/dependencies.dart';
import 'package:installments/app/router.dart';
import 'package:installments/core/platform/native_share.dart';
import 'package:installments/core/time/calendar_date.dart';
import 'package:installments/features/fees/domain/fee_table.dart';
import 'package:installments/features/fees/presentation/fee_table_cubit.dart';
import 'package:installments/features/simulation/domain/simulation_input.dart';
import 'package:installments/features/simulation/domain/simulation_result.dart';
import 'package:installments/features/simulation/domain/simulator.dart';
import 'package:installments/features/simulation/presentation/simulation_texts.dart';
import 'package:installments/features/simulation/presentation/widgets/comparison_view.dart';
import 'package:installments/features/simulation/presentation/widgets/schedule_view.dart';
import 'package:installments/features/simulation/presentation/widgets/summary_card.dart';
import 'package:material_ui/material_ui.dart';

/// Resultado completo de uma simulação, montado só a partir da URL e da
/// tabela de taxas atual.
class ResultPage extends StatelessWidget {
  const ResultPage({required this.input, super.key});

  /// `null` quando a URL não descreve uma simulação válida.
  final SimulationInput? input;

  @override
  Widget build(BuildContext context) {
    final input = this.input;
    if (input == null) return const _InvalidSimulation();

    return BlocBuilder<FeeTableCubit, FeeTableState>(
      builder: (context, feeState) => switch (feeState) {
        FeeTableLoading() => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        FeeTableReady(:final table) => _ResultScaffold(
          input: input,
          fees: table,
        ),
      },
    );
  }
}

class _ResultScaffold extends StatelessWidget {
  const _ResultScaffold({required this.input, required this.fees});

  final SimulationInput input;
  final FeeTable fees;

  @override
  Widget build(BuildContext context) {
    final deps = context.read<AppDependencies>();
    final saleDate = CalendarDate.fromLocal(deps.clock());
    final outcome = deps.simulator.simulate(
      input: input,
      fees: fees,
      saleDate: saleDate,
    );
    final comparison = deps.simulator.compareAll(
      input: input,
      fees: fees,
      saleDate: saleDate,
    );
    final result = switch (outcome) {
      Simulated(:final result) => result,
      Rejected() => null,
    };
    if (result == null) return const _InvalidSimulation();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Resultado'),
          leading: BackButton(onPressed: () => context.go(AppRoutes.simulator)),
          actions: [
            IconButton(
              tooltip: 'Compartilhar com o comprador',
              icon: const Icon(Icons.share),
              onPressed: () => _share(context, result),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Cronograma'),
              Tab(text: 'Comparar 1x–12x'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ScheduleView(
              header: SummaryCard(result: result),
              result: result,
            ),
            ComparisonView(
              outcomes: comparison,
              selectedInstallments: input.installments,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _share(BuildContext context, SimulationResult result) async {
    final text = SimulationTexts.shareForBuyer(result);
    final messenger = ScaffoldMessenger.of(context);
    final opened = await context.read<NativeShare>().shareText(
      text,
      subject: 'Simulação de parcelamento',
    );
    if (opened) return;
    await Clipboard.setData(ClipboardData(text: text));
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Resumo copiado para a área de transferência'),
      ),
    );
  }
}

class _InvalidSimulation extends StatelessWidget {
  const _InvalidSimulation();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Resultado')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.link_off, size: 48),
              const SizedBox(height: 12),
              const Text(
                'Este link não descreve uma simulação válida.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go(AppRoutes.simulator),
                child: const Text('Nova simulação'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
