import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:installments/core/money/basis_points.dart';
import 'package:installments/features/fees/domain/fee_table.dart';
import 'package:installments/features/fees/presentation/fee_table_cubit.dart';

import '../../helpers/fakes.dart';

void main() {
  final custom = FeeTable.standard.copyWith(mdrOneShot: const BasisPoints(100));

  blocTest<FeeTableCubit, FeeTableState>(
    'load emite a tabela salva',
    build: () => FeeTableCubit(FakeFeeTableRepository(table: custom)),
    act: (cubit) => cubit.load(),
    expect: () => [FeeTableReady(custom)],
  );

  blocTest<FeeTableCubit, FeeTableState>(
    'load com falha cai na tabela padrão',
    build: () => FeeTableCubit(FakeFeeTableRepository(fail: true)),
    act: (cubit) => cubit.load(),
    expect: () => [const FeeTableReady(FeeTable.standard)],
  );

  late FakeFeeTableRepository repository;

  blocTest<FeeTableCubit, FeeTableState>(
    'save passa por salvando e salvo',
    setUp: () => repository = FakeFeeTableRepository(),
    build: () => FeeTableCubit(repository),
    seed: () => const FeeTableReady(FeeTable.standard),
    act: (cubit) => cubit.save(custom),
    expect: () => [
      FeeTableReady(custom, saveStatus: FeeSaveStatus.saving),
      FeeTableReady(custom, saveStatus: FeeSaveStatus.saved),
    ],
    verify: (_) => expect(repository.table, custom),
  );

  blocTest<FeeTableCubit, FeeTableState>(
    'save com falha mantém a tabela anterior',
    build: () => FeeTableCubit(FakeFeeTableRepository(fail: true)),
    seed: () => const FeeTableReady(FeeTable.standard),
    act: (cubit) => cubit.save(custom),
    expect: () => [
      FeeTableReady(custom, saveStatus: FeeSaveStatus.saving),
      const FeeTableReady(FeeTable.standard, saveStatus: FeeSaveStatus.failed),
    ],
  );

  blocTest<FeeTableCubit, FeeTableState>(
    'save ignora tabela inválida sem tocar no repositório',
    setUp: () => repository = FakeFeeTableRepository(),
    build: () => FeeTableCubit(repository),
    seed: () => const FeeTableReady(FeeTable.standard),
    act: (cubit) =>
        cubit.save(custom.copyWith(mdrOneShot: const BasisPoints(5000))),
    expect: () => <FeeTableState>[],
    verify: (_) => expect(repository.saves, 0),
  );

  blocTest<FeeTableCubit, FeeTableState>(
    'reset volta à padrão',
    build: () => FeeTableCubit(FakeFeeTableRepository(table: custom)),
    seed: () => FeeTableReady(custom),
    act: (cubit) => cubit.reset(),
    expect: () => [
      const FeeTableReady(FeeTable.standard, saveStatus: FeeSaveStatus.saved),
    ],
  );

  blocTest<FeeTableCubit, FeeTableState>(
    'reset com falha mantém a tabela e avisa',
    build: () => FeeTableCubit(FakeFeeTableRepository(fail: true)),
    seed: () => FeeTableReady(custom),
    act: (cubit) => cubit.reset(),
    expect: () => [FeeTableReady(custom, saveStatus: FeeSaveStatus.failed)],
  );

  test('isDefault', () {
    expect(const FeeTableReady(FeeTable.standard).isDefault, isTrue);
    expect(FeeTableReady(custom).isDefault, isFalse);
  });
}
