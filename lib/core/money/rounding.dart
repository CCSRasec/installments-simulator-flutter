/// Divide [numerator] por [denominator] arredondando meio para cima
/// (o "arredondamento comercial": 0,5 centavo vira 1 centavo).
///
/// Só aceita valores não negativos: todo valor que passa por aqui é preço,
/// taxa ou desconto, e nenhum deles é negativo.
BigInt divideRoundHalfUp(BigInt numerator, BigInt denominator) {
  if (denominator <= BigInt.zero) {
    throw ArgumentError.value(denominator, 'denominator', 'must be > 0');
  }
  if (numerator < BigInt.zero) {
    throw ArgumentError.value(numerator, 'numerator', 'must be >= 0');
  }
  final quotient = numerator ~/ denominator;
  final remainder = numerator - quotient * denominator;
  return remainder * BigInt.two >= denominator
      ? quotient + BigInt.one
      : quotient;
}
