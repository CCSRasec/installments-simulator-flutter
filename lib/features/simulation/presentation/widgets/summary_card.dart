import 'package:installments/core/format/formatters.dart';
import 'package:installments/core/money/basis_points.dart';
import 'package:installments/features/simulation/domain/simulation_result.dart';
import 'package:installments/features/simulation/presentation/simulation_texts.dart';
import 'package:installments/features/simulation/presentation/widgets/value_row.dart';
import 'package:material_ui/material_ui.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({required this.result, super.key});

  final SimulationResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cost = result.merchantCostBasisPoints;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                SimulationTexts.installmentsLine(result),
                style: theme.textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 12),
            ValueRow(
              label: 'Total do comprador',
              value: AppFormat.money(result.buyerTotal),
            ),
            if (result.interest.cents > 0)
              ValueRow(
                label: 'Juros ao comprador',
                value: AppFormat.money(result.interest),
              ),
            ValueRow(
              label: 'MDR (${AppFormat.percent(result.mdrRate)})',
              value: '− ${AppFormat.money(result.mdrTotal)}',
            ),
            if (result.input.anticipate)
              ValueRow(
                label: 'Antecipação',
                value: '− ${AppFormat.money(result.anticipationTotal)}',
              ),
            const Divider(),
            ValueRow(
              label: 'Lojista recebe',
              value: AppFormat.money(result.merchantNet),
              emphasize: true,
            ),
            ValueRow(
              label: cost < 0
                  ? 'Ganho sobre o à vista'
                  : 'Custo sobre o à vista',
              value: AppFormat.percent(BasisPoints(cost.abs())),
            ),
          ],
        ),
      ),
    );
  }
}
