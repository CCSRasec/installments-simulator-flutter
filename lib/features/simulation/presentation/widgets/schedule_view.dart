import 'package:installments/core/format/formatters.dart';
import 'package:installments/features/simulation/domain/simulation_result.dart';
import 'package:installments/features/simulation/presentation/widgets/value_row.dart';
import 'package:material_ui/material_ui.dart';

class ScheduleView extends StatelessWidget {
  const ScheduleView({required this.header, required this.result, super.key});

  final Widget header;
  final SimulationResult result;

  @override
  Widget build(BuildContext context) {
    final receivables = result.receivables;
    final anticipated = result.input.anticipate;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: receivables.length + 2,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        if (index == 0) return header;
        if (index == 1) {
          return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              header: true,
              child: Text(
                anticipated
                    ? 'Recebimento antecipado em '
                          '${AppFormat.date(receivables.first.settlementDate)}'
                    : 'Recebimento das parcelas',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          );
        }
        return _ReceivableTile(
          receivable: receivables[index - 2],
          total: receivables.length,
          anticipated: anticipated,
        );
      },
    );
  }
}

class _ReceivableTile extends StatelessWidget {
  const _ReceivableTile({
    required this.receivable,
    required this.total,
    required this.anticipated,
  });

  final Receivable receivable;
  final int total;
  final bool anticipated;

  @override
  Widget build(BuildContext context) {
    final r = receivable;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Parcela ${r.number}/$total',
              style: theme.textTheme.titleSmall,
            ),
            ValueRow(
              label: anticipated ? 'Venceria em' : 'Cai em',
              value: AppFormat.date(r.dueDate),
            ),
            ValueRow(label: 'Bruto', value: AppFormat.money(r.gross)),
            ValueRow(label: 'MDR', value: '− ${AppFormat.money(r.mdr)}'),
            if (anticipated)
              ValueRow(
                label: 'Antecipação',
                value: '− ${AppFormat.money(r.anticipationDiscount)}',
              ),
            ValueRow(
              label: 'Líquido',
              value: AppFormat.money(r.net),
              emphasize: true,
            ),
          ],
        ),
      ),
    );
  }
}
