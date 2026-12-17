/// Taxa percentual em pontos-base: 1 bp = 0,01%, então 2,99% = 299 bp.
///
/// Duas casas decimais de percentual é a precisão com que taxas de cartão são
/// negociadas; guardar como inteiro evita `double` em qualquer cálculo.
extension type const BasisPoints(int value) {
  static const zero = BasisPoints(0);
  static const scale = 10000;

  static final _percentPattern = RegExp(r'^(\d{1,3})(?:[.,](\d{1,2}))?$');

  /// Lê "2,99", "2.99", "3" ou "0,5" como percentual. Devolve `null` se o
  /// texto não for um percentual com até duas casas decimais.
  static BasisPoints? tryParsePercent(String input) {
    final match = _percentPattern.firstMatch(input.trim());
    if (match == null) return null;
    final whole = int.parse(match.group(1)!);
    final fraction = (match.group(2) ?? '').padRight(2, '0');
    return BasisPoints(whole * 100 + int.parse(fraction));
  }

  bool get isZero => value == 0;

  BigInt get asBigInt => BigInt.from(value);

  /// "2,99" (sem o símbolo de %), sempre com duas casas.
  String toPercentText() {
    final whole = value ~/ 100;
    final fraction = (value % 100).toString().padLeft(2, '0');
    return '$whole,$fraction';
  }
}
