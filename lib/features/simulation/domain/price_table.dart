import 'package:installments/core/money/basis_points.dart';
import 'package:installments/core/money/money.dart';
import 'package:installments/core/money/rounding.dart';

/// Total que o comprador paga em [installments] parcelas iguais, pela Tabela
/// Price, com juros compostos de [monthlyRate] ao mês.
///
/// PMT = PV · i / (1 − (1 + i)^−n). Com i = r / 10000 a fórmula vira uma razão
/// de inteiros, e o total n · PMT é calculado exato em `BigInt` e arredondado
/// uma única vez, no fim (ADR 0003).
Money priceTableTotal({
  required Money principal,
  required BasisPoints monthlyRate,
  required int installments,
}) {
  if (installments < 1) {
    throw ArgumentError.value(installments, 'installments', 'must be >= 1');
  }
  if (monthlyRate.isZero) return principal;

  final scale = BigInt.from(BasisPoints.scale);
  final r = monthlyRate.asBigInt;
  final growth = (scale + r).pow(installments);
  final base = scale.pow(installments);
  final n = BigInt.from(installments);

  // n · PV · r · (s + r)^n / (s · ((s + r)^n − s^n))
  final numerator = n * principal.asBigInt * r * growth;
  final denominator = scale * (growth - base);
  return Money(divideRoundHalfUp(numerator, denominator).toInt());
}
