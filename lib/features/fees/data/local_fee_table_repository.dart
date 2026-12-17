import 'dart:convert';

import 'package:installments/core/money/basis_points.dart';
import 'package:installments/core/storage/key_value_store.dart';
import 'package:installments/features/fees/domain/fee_table.dart';
import 'package:installments/features/fees/domain/fee_table_repository.dart';

final class LocalFeeTableRepository implements FeeTableRepository {
  LocalFeeTableRepository(this._store);

  static const storageKey = 'fee_table.v1';

  final KeyValueStore _store;

  @override
  Future<FeeTable> load() async {
    final raw = await _store.read(storageKey);
    if (raw == null) return FeeTable.standard;
    final table = decode(raw);
    if (table == null) {
      await _store.remove(storageKey);
      return FeeTable.standard;
    }
    return table;
  }

  @override
  Future<void> save(FeeTable table) {
    if (table.firstInvalidField() case final field?) {
      throw ArgumentError.value(field, 'table', 'out of range');
    }
    return _store.write(storageKey, encode(table));
  }

  @override
  Future<void> reset() => _store.remove(storageKey);

  static String encode(FeeTable table) => jsonEncode({
    'mdrOneShot': table.mdrOneShot.value,
    'mdrUpToSix': table.mdrUpToSix.value,
    'mdrUpToTwelve': table.mdrUpToTwelve.value,
    'anticipationMonthly': table.anticipationMonthly.value,
    'buyerInterestMonthly': table.buyerInterestMonthly.value,
    'businessDaysOnly': table.businessDaysOnly,
  });

  /// Conteúdo com tipo errado ou taxa fora da faixa vale como ausente: melhor
  /// voltar à tabela padrão do que simular com uma taxa absurda.
  static FeeTable? decode(String raw) {
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (json case {
      'mdrOneShot': final int oneShot,
      'mdrUpToSix': final int upToSix,
      'mdrUpToTwelve': final int upToTwelve,
      'anticipationMonthly': final int anticipation,
      'buyerInterestMonthly': final int buyerInterest,
      'businessDaysOnly': final bool businessDaysOnly,
    }) {
      final table = FeeTable(
        mdrOneShot: BasisPoints(oneShot),
        mdrUpToSix: BasisPoints(upToSix),
        mdrUpToTwelve: BasisPoints(upToTwelve),
        anticipationMonthly: BasisPoints(anticipation),
        buyerInterestMonthly: BasisPoints(buyerInterest),
        businessDaysOnly: businessDaysOnly,
      );
      return table.firstInvalidField() == null ? table : null;
    }
    return null;
  }
}
