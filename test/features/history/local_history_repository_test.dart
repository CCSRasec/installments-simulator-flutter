import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:installments/core/money/money.dart';
import 'package:installments/features/history/data/local_history_repository.dart';
import 'package:installments/features/history/domain/history_entry.dart';
import 'package:installments/features/history/domain/history_repository.dart';
import 'package:installments/features/simulation/domain/interest_payer.dart';

import '../../helpers/fakes.dart';
import '../../helpers/fixtures.dart';

HistoryEntry entry(int minute, {int cents = 100000}) => HistoryEntry(
  createdAt: DateTime.utc(2026, 1, 15, 10, minute),
  input: input(cents: cents, installments: 3, payer: InterestPayer.buyer),
  buyerTotal: Money(cents + 100),
  merchantNet: Money(cents - 300),
  regularInstallment: const Money(33333),
);

void main() {
  const key = LocalHistoryRepository.storageKey;

  test('vazio quando nada foi salvo', () async {
    expect(await LocalHistoryRepository(InMemoryStore()).load(), isEmpty);
  });

  test('add grava no topo e persiste entre instâncias', () async {
    final store = InMemoryStore();
    await LocalHistoryRepository(store).add(entry(1));
    await LocalHistoryRepository(store).add(entry(2));
    expect(await LocalHistoryRepository(store).load(), [entry(2), entry(1)]);
  });

  test('guarda no máximo a capacidade, descartando as mais antigas', () async {
    final repository = LocalHistoryRepository(InMemoryStore());
    for (var i = 0; i <= HistoryRepository.capacity; i++) {
      await repository.add(entry(i));
    }
    final loaded = await repository.load();
    expect(loaded, hasLength(HistoryRepository.capacity));
    expect(loaded.first, entry(HistoryRepository.capacity));
    expect(loaded.last, entry(1));
  });

  test('clear apaga tudo', () async {
    final store = InMemoryStore();
    final repository = LocalHistoryRepository(store);
    await repository.add(entry(1));
    await repository.clear();
    expect(await repository.load(), isEmpty);
  });

  test('item estragado é pulado sem perder os outros', () async {
    final valid = jsonDecode(LocalHistoryRepository.encode([entry(1)])) as List;
    final raw = jsonEncode([
      valid.single,
      {'amount': 'mil'},
      {...valid.single as Map, 'payer': 'banco'},
      {...valid.single as Map, 'createdAt': '2026-01-15T10:00:00'},
      {...valid.single as Map, 'installments': 40},
      42,
    ]);
    final store = InMemoryStore({key: raw});
    expect(await LocalHistoryRepository(store).load(), [entry(1)]);
  });

  test('JSON quebrado ou que não é lista vira histórico vazio', () async {
    for (final raw in ['{', '{"a":1}']) {
      final store = InMemoryStore({key: raw});
      expect(await LocalHistoryRepository(store).load(), isEmpty, reason: raw);
    }
  });
}
