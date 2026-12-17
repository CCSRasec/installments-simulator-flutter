import 'package:installments/features/history/domain/history_entry.dart';

abstract interface class HistoryRepository {
  static const capacity = 20;

  /// Mais recente primeiro.
  Future<List<HistoryEntry>> load();

  /// Grava no topo e descarta o que passar de [capacity]. Devolve a lista nova.
  Future<List<HistoryEntry>> add(HistoryEntry entry);

  Future<void> clear();
}
