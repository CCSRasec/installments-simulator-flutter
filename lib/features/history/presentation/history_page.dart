import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:installments/app/router.dart';
import 'package:installments/core/format/formatters.dart';
import 'package:installments/features/history/domain/history_entry.dart';
import 'package:installments/features/history/presentation/history_cubit.dart';
import 'package:installments/features/simulation/presentation/simulation_texts.dart';
import 'package:installments/features/simulation/presentation/simulator_cubit.dart';
import 'package:material_ui/material_ui.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HistoryCubit, HistoryState>(
      listenWhen: (_, current) =>
          current is HistoryLoaded && current.lastWriteFailed,
      listener: (context, _) => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar o histórico')),
      ),
      builder: (context, state) {
        final entries = switch (state) {
          HistoryLoaded(:final entries) => entries,
          _ => const <HistoryEntry>[],
        };
        return Scaffold(
          appBar: AppBar(
            title: const Text('Histórico'),
            actions: [
              if (entries.isNotEmpty)
                IconButton(
                  tooltip: 'Limpar histórico',
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: () => _confirmClear(context),
                ),
            ],
          ),
          body: switch (state) {
            HistoryLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            HistoryFailure() => _Centered(
              icon: Icons.error_outline,
              text: 'Não foi possível ler o histórico.',
              action: TextButton(
                onPressed: () => context.read<HistoryCubit>().load(),
                child: const Text('Tentar de novo'),
              ),
            ),
            HistoryLoaded(entries: []) => const _Centered(
              icon: Icons.history_toggle_off,
              text: 'As simulações que você abrir aparecem aqui.',
            ),
            HistoryLoaded(:final entries) => ListView.separated(
              itemCount: entries.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) =>
                  _HistoryTile(entry: entries[index]),
            ),
          },
        );
      },
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final cubit = context.read<HistoryCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpar histórico?'),
        content: const Text('As simulações salvas serão apagadas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Limpar'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await cubit.clear();
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final input = entry.input;
    return ListTile(
      title: Text('${AppFormat.money(input.amount)} em ${input.installments}x'),
      subtitle: Text(
        '${SimulationTexts.payer(input.payer)}'
        '${input.anticipate ? ' · antecipado' : ''}\n'
        'Lojista recebeu ${AppFormat.money(entry.merchantNet)} · '
        '${AppFormat.dateTime(entry.createdAt)}',
      ),
      isThreeLine: true,
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        context.read<SimulatorCubit>().restore(input);
        context.go(AppRoutes.simulator);
      },
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            ?action,
          ],
        ),
      ),
    );
  }
}
