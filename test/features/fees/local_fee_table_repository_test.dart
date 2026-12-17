import 'package:flutter_test/flutter_test.dart';
import 'package:installments/core/money/basis_points.dart';
import 'package:installments/features/fees/data/local_fee_table_repository.dart';
import 'package:installments/features/fees/domain/fee_table.dart';

import '../../helpers/fakes.dart';

void main() {
  const key = LocalFeeTableRepository.storageKey;
  final custom = FeeTable.standard.copyWith(
    mdrOneShot: const BasisPoints(150),
    anticipationMonthly: BasisPoints.zero,
    businessDaysOnly: true,
  );

  test('sem nada salvo devolve a tabela padrão', () async {
    final repository = LocalFeeTableRepository(InMemoryStore());
    expect(await repository.load(), FeeTable.standard);
  });

  test('salva e lê de volta', () async {
    final store = InMemoryStore();
    await LocalFeeTableRepository(store).save(custom);
    expect(await LocalFeeTableRepository(store).load(), custom);
  });

  test('reset volta para a padrão', () async {
    final store = InMemoryStore();
    final repository = LocalFeeTableRepository(store);
    await repository.save(custom);
    await repository.reset();
    expect(store.values, isEmpty);
    expect(await repository.load(), FeeTable.standard);
  });

  test('recusa salvar tabela fora da faixa', () async {
    final repository = LocalFeeTableRepository(InMemoryStore());
    final invalid = custom.copyWith(mdrOneShot: const BasisPoints(2001));
    expect(() => repository.save(invalid), throwsArgumentError);
  });

  for (final (name, raw) in [
    ('JSON quebrado', '{'),
    ('lista em vez de objeto', '[]'),
    ('tipo errado', '{"mdrOneShot":"2,99"}'),
    (
      'taxa fora da faixa',
      '{"mdrOneShot":9999,"mdrUpToSix":1,"mdrUpToTwelve":1,'
          '"anticipationMonthly":1,"buyerInterestMonthly":1,'
          '"businessDaysOnly":false}',
    ),
  ]) {
    test('conteúdo inválido ($name) vira padrão e é apagado', () async {
      final store = InMemoryStore({key: raw});
      expect(await LocalFeeTableRepository(store).load(), FeeTable.standard);
      expect(store.values.containsKey(key), isFalse);
    });
  }
}
