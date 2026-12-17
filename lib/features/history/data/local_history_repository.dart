import 'dart:convert';

import 'package:installments/core/money/money.dart';
import 'package:installments/core/storage/key_value_store.dart';
import 'package:installments/features/history/domain/history_entry.dart';
import 'package:installments/features/history/domain/history_repository.dart';
import 'package:installments/features/simulation/domain/interest_payer.dart';
import 'package:installments/features/simulation/domain/simulation_input.dart';

final class LocalHistoryRepository implements HistoryRepository {
  LocalHistoryRepository(this._store);

  static const storageKey = 'history.v1';

  final KeyValueStore _store;

  @override
  Future<List<HistoryEntry>> load() async {
    final raw = await _store.read(storageKey);
    if (raw == null) return const [];
    return List.unmodifiable(decode(raw));
  }

  @override
  Future<List<HistoryEntry>> add(HistoryEntry entry) async {
    final current = await load();
    final updated = List<HistoryEntry>.unmodifiable(
      [entry, ...current].take(HistoryRepository.capacity),
    );
    await _store.write(storageKey, encode(updated));
    return updated;
  }

  @override
  Future<void> clear() => _store.remove(storageKey);

  static String encode(List<HistoryEntry> entries) => jsonEncode([
    for (final e in entries)
      {
        'createdAt': e.createdAt.toUtc().toIso8601String(),
        'amount': e.input.amount.cents,
        'installments': e.input.installments,
        'payer': e.input.payer.name,
        'anticipate': e.input.anticipate,
        'buyerTotal': e.buyerTotal.cents,
        'merchantNet': e.merchantNet.cents,
        'regularInstallment': e.regularInstallment.cents,
      },
  ]);

  /// Item ilegível é pulado sozinho: um registro estragado não apaga o resto.
  static List<HistoryEntry> decode(String raw) {
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return const [];
    }
    if (json is! List<Object?>) return const [];
    return [for (final item in json) ?_entryFrom(item)];
  }

  static HistoryEntry? _entryFrom(Object? item) {
    if (item case {
      'createdAt': final String createdAt,
      'amount': final int amount,
      'installments': final int installments,
      'payer': final String payerName,
      'anticipate': final bool anticipate,
      'buyerTotal': final int buyerTotal,
      'merchantNet': final int merchantNet,
      'regularInstallment': final int regularInstallment,
    }) {
      final date = DateTime.tryParse(createdAt);
      final payer = InterestPayer.values.asNameMap()[payerName];
      if (date == null || !date.isUtc || payer == null) return null;
      final input = SimulationInput(
        amount: Money(amount),
        installments: installments,
        payer: payer,
        anticipate: anticipate,
      );
      if (input.validate() != null) return null;
      return HistoryEntry(
        createdAt: date,
        input: input,
        buyerTotal: Money(buyerTotal),
        merchantNet: Money(merchantNet),
        regularInstallment: Money(regularInstallment),
      );
    }
    return null;
  }
}
