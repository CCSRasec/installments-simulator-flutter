/// Valor monetário em centavos de real.
///
/// `extension type` não aloca objeto: em tempo de execução é um `int`, mas o
/// compilador impede misturar centavos com quantidade de parcelas ou dias.
extension type const Money(int cents) {
  static const zero = Money(0);

  Money operator +(Money other) => Money(cents + other.cents);

  Money operator -(Money other) => Money(cents - other.cents);

  Money operator *(int factor) => Money(cents * factor);

  bool operator <(Money other) => cents < other.cents;

  bool operator <=(Money other) => cents <= other.cents;

  bool operator >(Money other) => cents > other.cents;

  bool operator >=(Money other) => cents >= other.cents;

  bool get isNegative => cents < 0;

  BigInt get asBigInt => BigInt.from(cents);

  Money clamp(Money min, Money max) => Money(cents.clamp(min.cents, max.cents));

  /// Divide em [parts] partes inteiras cuja soma é exatamente este valor.
  ///
  /// Os centavos que sobram da divisão vão todos para a primeira parte
  /// (ADR 0003).
  List<Money> split(int parts) {
    if (parts < 1) throw ArgumentError.value(parts, 'parts', 'must be >= 1');
    if (cents < 0) throw StateError('cannot split a negative amount');
    final base = cents ~/ parts;
    final remainder = cents - base * parts;
    return List<Money>.generate(
      parts,
      (i) => Money(i == 0 ? base + remainder : base),
      growable: false,
    );
  }
}

extension MoneyIterableSum on Iterable<Money> {
  Money sum() => fold(Money.zero, (acc, value) => acc + value);
}
