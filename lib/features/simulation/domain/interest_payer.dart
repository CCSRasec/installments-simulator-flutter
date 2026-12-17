/// Quem paga o custo de parcelar.
enum InterestPayer {
  /// "Parcelado sem juros": o comprador paga o preço à vista dividido e o
  /// lojista absorve o MDR maior das faixas parceladas.
  merchant,

  /// "Parcelado com juros": o preço é corrigido pela Tabela Price com a taxa
  /// mensal da tabela, e o comprador paga a diferença.
  buyer,
}
