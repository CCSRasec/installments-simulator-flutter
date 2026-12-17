import 'package:installments/core/platform/native_share.dart';
import 'package:installments/core/storage/key_value_store.dart';
import 'package:installments/features/fees/domain/fee_table.dart';
import 'package:installments/features/fees/domain/fee_table_repository.dart';
import 'package:installments/features/history/domain/history_entry.dart';
import 'package:installments/features/history/domain/history_repository.dart';

final class InMemoryStore implements KeyValueStore {
  InMemoryStore([Map<String, String>? initial]) : values = {...?initial};

  final Map<String, String> values;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);
}

/// Store que falha em toda operação, para os caminhos de erro.
final class FailingStore implements KeyValueStore {
  @override
  Future<String?> read(String key) => Future.error(StateError('read'));

  @override
  Future<void> write(String key, String value) =>
      Future.error(StateError('write'));

  @override
  Future<void> remove(String key) => Future.error(StateError('remove'));
}

final class FakeFeeTableRepository implements FeeTableRepository {
  FakeFeeTableRepository({this.table = FeeTable.standard, this.fail = false});

  FeeTable table;
  bool fail;
  int saves = 0;

  @override
  Future<FeeTable> load() async {
    if (fail) throw StateError('load');
    return table;
  }

  @override
  Future<void> save(FeeTable table) async {
    if (fail) throw StateError('save');
    saves++;
    this.table = table;
  }

  @override
  Future<void> reset() async {
    if (fail) throw StateError('reset');
    table = FeeTable.standard;
  }
}

final class FakeHistoryRepository implements HistoryRepository {
  FakeHistoryRepository({List<HistoryEntry>? entries, this.fail = false})
    : entries = [...?entries];

  final List<HistoryEntry> entries;
  bool fail;

  @override
  Future<List<HistoryEntry>> load() async {
    if (fail) throw StateError('load');
    return List.unmodifiable(entries);
  }

  @override
  Future<List<HistoryEntry>> add(HistoryEntry entry) async {
    if (fail) throw StateError('add');
    entries.insert(0, entry);
    return List.unmodifiable(entries);
  }

  @override
  Future<void> clear() async {
    if (fail) throw StateError('clear');
    entries.clear();
  }
}

final class FakeNativeShare implements NativeShare {
  FakeNativeShare({this.opens = true});

  final bool opens;
  final List<String> shared = [];

  @override
  Future<bool> shareText(String text, {String? subject}) async {
    shared.add(text);
    return opens;
  }
}
