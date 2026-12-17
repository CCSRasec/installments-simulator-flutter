import 'package:flutter_test/flutter_test.dart';
import 'package:installments/core/money/basis_points.dart';
import 'package:installments/core/money/money.dart';
import 'package:installments/core/money/rounding.dart';

void main() {
  group('Money.split', () {
    test('divisão exata fica igual em todas as partes', () {
      expect(const Money(1200).split(12), everyElement(const Money(100)));
    });

    test('a sobra vai inteira para a primeira parte', () {
      final parts = const Money(100000).split(12);
      expect(parts.first, const Money(8337));
      expect(parts.skip(1), everyElement(const Money(8333)));
      expect(parts.sum(), const Money(100000));
    });

    test('uma parte devolve o próprio valor', () {
      expect(const Money(12345).split(1), [const Money(12345)]);
    });

    test('valor menor que o número de partes', () {
      final parts = const Money(5).split(12);
      expect(parts.first, const Money(5));
      expect(parts.skip(1), everyElement(Money.zero));
    });

    test('rejeita zero partes e valor negativo', () {
      expect(() => const Money(100).split(0), throwsArgumentError);
      expect(() => const Money(-1).split(2), throwsStateError);
    });
  });

  test('operadores e clamp', () {
    expect(const Money(150) + const Money(50), const Money(200));
    expect(const Money(150) - const Money(200), const Money(-50));
    expect((const Money(150) - const Money(200)).isNegative, isTrue);
    expect(const Money(150) * 3, const Money(450));
    expect(const Money(1) < const Money(2), isTrue);
    expect(const Money(2) <= const Money(2), isTrue);
    expect(const Money(3) > const Money(2), isTrue);
    expect(const Money(2) >= const Money(3), isFalse);
    expect(const Money(-5).clamp(Money.zero, const Money(10)), Money.zero);
    expect(<Money>[].sum(), Money.zero);
  });

  group('divideRoundHalfUp', () {
    BigInt b(int v) => BigInt.from(v);

    test('meio centavo sobe', () {
      expect(divideRoundHalfUp(b(5), b(2)), b(3));
      expect(divideRoundHalfUp(b(10001), b(2)), b(5001));
    });

    test('abaixo do meio desce', () {
      expect(divideRoundHalfUp(b(4999), b(1000)), b(5));
      expect(divideRoundHalfUp(b(4499), b(1000)), b(4));
    });

    test('exato não muda', () {
      expect(divideRoundHalfUp(b(10), b(5)), b(2));
      expect(divideRoundHalfUp(BigInt.zero, b(7)), BigInt.zero);
    });

    test('rejeita denominador zero e numerador negativo', () {
      expect(() => divideRoundHalfUp(b(1), BigInt.zero), throwsArgumentError);
      expect(() => divideRoundHalfUp(b(-1), b(2)), throwsArgumentError);
    });
  });

  group('BasisPoints', () {
    test('lê percentuais com vírgula, ponto ou inteiro', () {
      expect(BasisPoints.tryParsePercent('2,99'), const BasisPoints(299));
      expect(BasisPoints.tryParsePercent('2.99'), const BasisPoints(299));
      expect(BasisPoints.tryParsePercent(' 3 '), const BasisPoints(300));
      expect(BasisPoints.tryParsePercent('0,5'), const BasisPoints(50));
      expect(BasisPoints.tryParsePercent('0'), BasisPoints.zero);
    });

    test('recusa texto que não é percentual de até duas casas', () {
      for (final text in ['', 'abc', '2,999', '-1', '1,2,3', '1234', ',5']) {
        expect(BasisPoints.tryParsePercent(text), isNull, reason: text);
      }
    });

    test('formata sempre com duas casas', () {
      expect(const BasisPoints(299).toPercentText(), '2,99');
      expect(const BasisPoints(50).toPercentText(), '0,50');
      expect(const BasisPoints(1500).toPercentText(), '15,00');
      expect(BasisPoints.zero.isZero, isTrue);
    });
  });
}
