import 'package:flutter_test/flutter_test.dart';
import 'package:installments/core/money/basis_points.dart';
import 'package:installments/features/fees/domain/fee_table.dart';

void main() {
  test('MdrTier cobre 1 a 12 e recusa o resto', () {
    expect(MdrTier.forInstallments(1), MdrTier.oneShot);
    expect(MdrTier.forInstallments(2), MdrTier.upToSix);
    expect(MdrTier.forInstallments(6), MdrTier.upToSix);
    expect(MdrTier.forInstallments(7), MdrTier.upToTwelve);
    expect(MdrTier.forInstallments(12), MdrTier.upToTwelve);
    expect(() => MdrTier.forInstallments(0), throwsRangeError);
    expect(() => MdrTier.forInstallments(13), throwsRangeError);
  });

  test('tabela padrão é válida', () {
    expect(FeeTable.standard.firstInvalidField(), isNull);
  });

  test('aponta o primeiro campo fora da faixa', () {
    final table = FeeTable.standard.copyWith(
      anticipationMonthly: const BasisPoints(801),
      buyerInterestMonthly: const BasisPoints(1501),
    );
    expect(table.firstInvalidField(), FeeField.anticipationMonthly);
  });

  test('limite exato é aceito; negativo não', () {
    final atMax = FeeTable.standard.copyWith(mdrUpToTwelve: FeeTable.maxMdr);
    expect(atMax.firstInvalidField(), isNull);
    final negative = FeeTable.standard.copyWith(
      mdrOneShot: const BasisPoints(-1),
    );
    expect(negative.firstInvalidField(), FeeField.mdrOneShot);
  });

  test('FeeField lê e escreve o campo certo', () {
    for (final field in FeeField.values) {
      final updated = field.write(FeeTable.standard, const BasisPoints(123));
      expect(field.read(updated), const BasisPoints(123), reason: field.name);
      final others = FeeField.values.where((f) => f != field);
      for (final other in others) {
        expect(
          other.read(updated),
          other.read(FeeTable.standard),
          reason: '${field.name} alterou ${other.name}',
        );
      }
    }
  });
}
