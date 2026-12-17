import 'package:flutter_test/flutter_test.dart';
import 'package:installments/core/money/basis_points.dart';
import 'package:installments/core/money/money.dart';
import 'package:installments/features/simulation/domain/price_table.dart';

void main() {
  Money total(int cents, int bp, int n) => priceTableTotal(
    principal: Money(cents),
    monthlyRate: BasisPoints(bp),
    installments: n,
  );

  // Esperados conferidos com frações exatas (Python `fractions`), fora do app.
  test(r'R$ 1.000,00 em 12x a 2,99% a.m.: 120.482,55 centavos → 120.483', () {
    expect(total(100000, 299, 12), const Money(120483));
  });

  test(r'R$ 1.000,00 em 2x a 2,99% a.m.', () {
    expect(total(100000, 299, 2), const Money(104507));
  });

  test(r'R$ 1.500,00 em 10x a 1,99% a.m.', () {
    expect(total(150000, 199, 10), const Money(166902));
  });

  test('1 parcela é capital vezes (1 + i)', () {
    expect(total(100000, 299, 1), const Money(102990));
  });

  test('arredonda meio centavo para cima (5000 · 1,0001 = 5000,5)', () {
    expect(total(5000, 1, 1), const Money(5001));
  });

  test(r'abaixo do meio centavo arredonda para baixo (R$ 10 em 2x)', () {
    // 1045,07 centavos
    expect(total(1000, 299, 2), const Money(1045));
  });

  test('taxa zero devolve o capital, sem dividir por zero', () {
    expect(total(100000, 0, 12), const Money(100000));
  });

  test('valor e taxa máximos não estouram (BigInt no meio da conta)', () {
    expect(total(100000000, 1500, 12), const Money(221376931));
  });

  test('mais parcelas, total maior', () {
    final totals = [for (var n = 1; n <= 12; n++) total(100000, 299, n)];
    for (var i = 1; i < totals.length; i++) {
      expect(totals[i] > totals[i - 1], isTrue, reason: '${i + 1}x');
    }
  });

  test('rejeita zero parcelas', () {
    expect(() => total(100, 299, 0), throwsArgumentError);
  });
}
