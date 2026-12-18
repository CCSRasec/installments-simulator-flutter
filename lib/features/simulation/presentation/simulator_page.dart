import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:installments/app/router.dart';
import 'package:installments/core/format/cents_input_formatter.dart';
import 'package:installments/core/format/formatters.dart';
import 'package:installments/features/history/presentation/history_cubit.dart';
import 'package:installments/features/simulation/domain/interest_payer.dart';
import 'package:installments/features/simulation/domain/simulator.dart';
import 'package:installments/features/simulation/presentation/simulation_texts.dart';
import 'package:installments/features/simulation/presentation/simulator_cubit.dart';
import 'package:installments/features/simulation/presentation/widgets/summary_card.dart';
import 'package:material_ui/material_ui.dart';

class SimulatorPage extends StatefulWidget {
  const SimulatorPage({super.key});

  @override
  State<SimulatorPage> createState() => _SimulatorPageState();
}

class _SimulatorPageState extends State<SimulatorPage> {
  late final TextEditingController _amount;

  @override
  void initState() {
    super.initState();
    final amount = context.read<SimulatorCubit>().state.input.amount;
    _amount = TextEditingController(
      text: amount.cents == 0 ? '' : AppFormat.moneyPlain(amount),
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _openResult(SimulatorState state) {
    if (state.outcome case Simulated(:final result)) {
      unawaited(HapticFeedback.mediumImpact());
      unawaited(context.read<HistoryCubit>().record(result));
      context.go(AppRoutes.resultFor(result.input));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Simular parcelamento')),
      body: BlocConsumer<SimulatorCubit, SimulatorState>(
        // Restaurar do histórico muda o valor por fora do campo de texto.
        listenWhen: (previous, current) =>
            previous.input.amount != current.input.amount,
        listener: (context, state) {
          if (CentsInputFormatter.parse(_amount.text) != state.input.amount) {
            _amount.text = AppFormat.moneyPlain(state.input.amount);
          }
        },
        builder: (context, state) {
          final cubit = context.read<SimulatorCubit>();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                key: const Key('amountField'),
                controller: _amount,
                keyboardType: TextInputType.number,
                inputFormatters: const [CentsInputFormatter()],
                decoration: const InputDecoration(
                  labelText: 'Valor da venda',
                  prefixText: r'R$ ',
                  hintText: '0,00',
                ),
                onChanged: (text) =>
                    cubit.amountChanged(CentsInputFormatter.parse(text)),
              ),
              const SizedBox(height: 16),
              Text('Juros do parcelamento', style: _labelStyle(context)),
              const SizedBox(height: 8),
              SegmentedButton<InterestPayer>(
                segments: [
                  for (final payer in InterestPayer.values)
                    ButtonSegment(
                      value: payer,
                      label: Text(SimulationTexts.payer(payer)),
                    ),
                ],
                selected: {state.input.payer},
                onSelectionChanged: (selection) =>
                    cubit.payerChanged(selection.single),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                // Restaurar do histórico precisa recriar o campo.
                key: ValueKey(
                  'installments-${state.input.installments}-'
                  '${state.maxInstallments}',
                ),
                initialValue: state.input.installments,
                decoration: const InputDecoration(labelText: 'Parcelas'),
                // A key muda ao escolher e o foco cairia de volta no valor.
                onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                items: [
                  for (var n = 1; n <= state.maxInstallments; n++)
                    DropdownMenuItem(value: n, child: Text('${n}x')),
                ],
                onChanged: (value) {
                  if (value != null) cubit.installmentsChanged(value);
                },
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Antecipar recebimento'),
                subtitle: Text(
                  'Tudo em D+1, com desconto de '
                  '${AppFormat.percent(state.fees.anticipationMonthly)} '
                  'ao mês, pró-rata',
                ),
                value: state.input.anticipate,
                onChanged: (value) =>
                    cubit.anticipateChanged(anticipate: value),
              ),
              const SizedBox(height: 8),
              _Preview(state: state),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('simulateButton'),
                onPressed: state.outcome is Simulated
                    ? () => _openResult(state)
                    : null,
                icon: const Icon(Icons.receipt_long),
                label: const Text('Ver cronograma e comparação'),
              ),
            ],
          );
        },
      ),
    );
  }

  TextStyle? _labelStyle(BuildContext context) =>
      Theme.of(context).textTheme.labelLarge;
}

class _Preview extends StatelessWidget {
  const _Preview({required this.state});

  final SimulatorState state;

  @override
  Widget build(BuildContext context) {
    if (state.isPristine) {
      return const _Message(
        icon: Icons.point_of_sale,
        text:
            'Digite o valor da venda para ver parcelas, taxas e quanto '
            'você recebe.',
      );
    }
    return switch (state.outcome) {
      Simulated(:final result) => SummaryCard(result: result),
      Rejected(:final error) => _Message(
        icon: Icons.info_outline,
        text: SimulationTexts.inputError(error),
      ),
    };
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(leading: Icon(icon), title: Text(text)),
    );
  }
}
