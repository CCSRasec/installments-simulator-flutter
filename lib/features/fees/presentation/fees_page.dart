import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:installments/core/format/formatters.dart';
import 'package:installments/core/money/basis_points.dart';
import 'package:installments/features/fees/domain/fee_table.dart';
import 'package:installments/features/fees/presentation/fee_table_cubit.dart';
import 'package:material_ui/material_ui.dart';

class FeesPage extends StatelessWidget {
  const FeesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Taxas')),
      body: BlocConsumer<FeeTableCubit, FeeTableState>(
        listenWhen: (previous, current) =>
            current is FeeTableReady &&
            (current.saveStatus == FeeSaveStatus.saved ||
                current.saveStatus == FeeSaveStatus.failed),
        listener: (context, state) {
          final failed =
              state is FeeTableReady &&
              state.saveStatus == FeeSaveStatus.failed;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                failed ? 'Não foi possível salvar as taxas' : 'Taxas salvas',
              ),
            ),
          );
        },
        // O formulário só é recriado quando a tabela muda por fora dele
        // (carga inicial ou restaurar padrão), não a cada status de gravação.
        buildWhen: (previous, current) =>
            current is! FeeTableReady ||
            previous is! FeeTableReady ||
            previous.table != current.table,
        builder: (context, state) => switch (state) {
          FeeTableLoading() => const Center(child: CircularProgressIndicator()),
          FeeTableReady(:final table) => _FeesForm(
            key: ValueKey(table),
            initial: table,
          ),
        },
      ),
    );
  }
}

class _FeesForm extends StatefulWidget {
  const _FeesForm({required this.initial, super.key});

  final FeeTable initial;

  @override
  State<_FeesForm> createState() => _FeesFormState();
}

class _FeesFormState extends State<_FeesForm> {
  final _formKey = GlobalKey<FormState>();
  late final Map<FeeField, TextEditingController> _controllers = {
    for (final field in FeeField.values)
      field: TextEditingController(
        text: field.read(widget.initial).toPercentText(),
      ),
  };
  late bool _businessDaysOnly = widget.initial.businessDaysOnly;

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  static String _label(FeeField field) => switch (field) {
    FeeField.mdrOneShot => 'MDR crédito à vista (1x)',
    FeeField.mdrUpToSix => 'MDR parcelado 2x a 6x',
    FeeField.mdrUpToTwelve => 'MDR parcelado 7x a 12x',
    FeeField.anticipationMonthly => 'Antecipação (% ao mês)',
    FeeField.buyerInterestMonthly => 'Juros ao comprador (% ao mês)',
  };

  String? _validate(FeeField field, String? text) {
    final rate = BasisPoints.tryParsePercent(text ?? '');
    if (rate == null) return 'Use um percentual, ex.: 2,99';
    if (rate.value > field.max.value) {
      return 'Máximo de ${AppFormat.percent(field.max)}';
    }
    return null;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    var table = widget.initial.copyWith(businessDaysOnly: _businessDaysOnly);
    for (final MapEntry(key: field, value: controller)
        in _controllers.entries) {
      table = field.write(table, BasisPoints.tryParsePercent(controller.text)!);
    }
    FocusScope.of(context).unfocus();
    unawaited(context.read<FeeTableCubit>().save(table));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Valores de exemplo. Ajuste para as taxas do seu contrato; elas '
            'ficam salvas só neste aparelho.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          for (final field in FeeField.values) ...[
            TextFormField(
              key: Key('fee-${field.name}'),
              controller: _controllers[field],
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: _label(field),
                suffixText: '%',
              ),
              validator: (text) => _validate(field, text),
            ),
            const SizedBox(height: 12),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Receber só em dia útil'),
            subtitle: const Text(
              'Sábado e domingo passam para segunda. Feriados não entram.',
            ),
            value: _businessDaysOnly,
            onChanged: (value) => setState(() => _businessDaysOnly = value),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('saveFees'),
            onPressed: _save,
            child: const Text('Salvar taxas'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => unawaited(context.read<FeeTableCubit>().reset()),
            child: const Text('Restaurar valores de exemplo'),
          ),
        ],
      ),
    );
  }
}
