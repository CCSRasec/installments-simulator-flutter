import 'package:installments/core/format/formatters.dart';
import 'package:installments/features/simulation/domain/simulation_result.dart';
import 'package:installments/features/simulation/domain/simulator.dart';
import 'package:installments/features/simulation/presentation/simulation_texts.dart';
import 'package:installments/features/simulation/presentation/widgets/comparison_chart.dart';
import 'package:material_ui/material_ui.dart';

class ComparisonView extends StatelessWidget {
  const ComparisonView({
    required this.outcomes,
    required this.selectedInstallments,
    super.key,
  });

  /// Índice 0 é 1x, índice 11 é 12x.
  final List<SimulationOutcome> outcomes;
  final int selectedInstallments;

  @override
  Widget build(BuildContext context) {
    final results = [
      for (final o in outcomes)
        if (o case Simulated(:final result)) result,
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ComparisonChart(
          results: results,
          selectedInstallments: selectedInstallments,
        ),
        const SizedBox(height: 16),
        for (final (index, outcome) in outcomes.indexed)
          _ComparisonRow(
            installments: index + 1,
            outcome: outcome,
            selected: index + 1 == selectedInstallments,
          ),
      ],
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.installments,
    required this.outcome,
    required this.selected,
  });

  final int installments;
  final SimulationOutcome outcome;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      selected: selected,
      child: Card(
        color: selected ? theme.colorScheme.secondaryContainer : null,
        child: ListTile(
          leading: CircleAvatar(child: Text('${installments}x')),
          title: switch (outcome) {
            Simulated(:final result) => Text(
              SimulationTexts.installmentsLine(result),
            ),
            Rejected(:final error) => Text(SimulationTexts.inputError(error)),
          },
          subtitle: switch (outcome) {
            Simulated(:final result) => Text(_details(result)),
            Rejected() => null,
          },
        ),
      ),
    );
  }

  String _details(SimulationResult result) =>
      'Total do comprador ${AppFormat.money(result.buyerTotal)}\n'
      'Lojista recebe ${AppFormat.money(result.merchantNet)}';
}
