import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:installments/features/fees/domain/fee_table.dart';
import 'package:installments/features/history/domain/history_entry.dart';
import 'package:installments/features/history/presentation/history_cubit.dart';
import 'package:installments/features/simulation/domain/simulation_result.dart';
import 'package:installments/features/simulation/domain/simulator.dart';

import '../../helpers/fakes.dart';
import '../../helpers/fixtures.dart';

void main() {
  final result = (const Simulator().simulate(
    input: input(installments: 2),
    fees: FeeTable.standard,
    saleDate: saleDate,
  ) as Simulated).result;
  final recorded = HistoryEntry.fromResult(result, fixedNow);

  HistoryCubit build(FakeHistoryRepository repository) =>
      HistoryCubit(repository: repository, clock: fixedClock);

  blocTest<HistoryCubit, HistoryState>(
    'load emite carregando e a lista',
    build: () => build(FakeHistoryRepository(entries: [recorded])),
    act: (cubit) => cubit.load(),
    expect: () => [
      const HistoryLoading(),
      HistoryLoaded([recorded]),
    ],
  );

  blocTest<HistoryCubit, HistoryState>(
    'load com falha emite erro',
    build: () => build(FakeHistoryRepository(fail: true)),
    act: (cubit) => cubit.load(),
    expect: () => [const HistoryLoading(), const HistoryFailure()],
  );

  blocTest<HistoryCubit, HistoryState>(
    'record grava o retrato com o horário do relógio injetado',
    build: () => build(FakeHistoryRepository()),
    seed: () => const HistoryLoaded([]),
    act: (cubit) => cubit.record(result),
    expect: () => [
      HistoryLoaded([recorded]),
    ],
    verify: (cubit) {
      final entry = (cubit.state as HistoryLoaded).entries.single;
      expect(entry.createdAt, fixedNow);
      expect(entry.merchantNet, result.merchantNet);
      expect(entry.buyerTotal, result.buyerTotal);
    },
  );

  blocTest<HistoryCubit, HistoryState>(
    'record com falha mantém a lista e sinaliza',
    build: () => build(FakeHistoryRepository(fail: true)),
    seed: () => HistoryLoaded([recorded]),
    act: (cubit) => cubit.record(result),
    expect: () => [
      HistoryLoaded([recorded], lastWriteFailed: true),
    ],
  );

  blocTest<HistoryCubit, HistoryState>(
    'clear esvazia',
    build: () => build(FakeHistoryRepository(entries: [recorded])),
    seed: () => HistoryLoaded([recorded]),
    act: (cubit) => cubit.clear(),
    expect: () => [const HistoryLoaded([])],
  );

  blocTest<HistoryCubit, HistoryState>(
    'clear com falha mantém a lista',
    build: () => build(FakeHistoryRepository(fail: true)),
    seed: () => HistoryLoaded([recorded]),
    act: (cubit) => cubit.clear(),
    expect: () => [
      HistoryLoaded([recorded], lastWriteFailed: true),
    ],
  );

  test('HistoryEntry guarda o horário em UTC', () {
    final local = DateTime(2026, 1, 15, 10);
    expect(HistoryEntry.fromResult(result, local).createdAt.isUtc, isTrue);
    expect(result, isA<SimulationResult>());
  });
}
