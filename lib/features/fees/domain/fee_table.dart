import 'package:equatable/equatable.dart';
import 'package:installments/core/money/basis_points.dart';

/// Faixas de MDR pelo número de parcelas, como as maquininhas costumam cobrar.
enum MdrTier {
  oneShot(1, 1),
  upToSix(2, 6),
  upToTwelve(7, 12);

  MdrTier(this.minInstallments, this.maxInstallments);

  final int minInstallments;
  final int maxInstallments;

  static MdrTier forInstallments(int installments) => switch (installments) {
    1 => oneShot,
    >= 2 && <= 6 => upToSix,
    >= 7 && <= 12 => upToTwelve,
    _ => throw RangeError.range(installments, 1, 12, 'installments'),
  };
}

/// Taxas que o lojista paga e cobra. Os valores padrão são exemplos
/// genéricos, sem relação com nenhuma adquirente.
final class FeeTable extends Equatable {
  const FeeTable({
    required this.mdrOneShot,
    required this.mdrUpToSix,
    required this.mdrUpToTwelve,
    required this.anticipationMonthly,
    required this.buyerInterestMonthly,
    this.businessDaysOnly = false,
  });

  static const standard = FeeTable(
    mdrOneShot: BasisPoints(299),
    mdrUpToSix: BasisPoints(349),
    mdrUpToTwelve: BasisPoints(399),
    anticipationMonthly: BasisPoints(199),
    buyerInterestMonthly: BasisPoints(299),
  );

  static const maxMdr = BasisPoints(2000);
  static const maxAnticipationMonthly = BasisPoints(800);
  static const maxBuyerInterestMonthly = BasisPoints(1500);

  final BasisPoints mdrOneShot;
  final BasisPoints mdrUpToSix;
  final BasisPoints mdrUpToTwelve;

  /// Desconto mensal, aplicado pró-rata por dia, para receber antes.
  final BasisPoints anticipationMonthly;

  /// Juros compostos mensais repassados ao comprador (Tabela Price).
  final BasisPoints buyerInterestMonthly;

  /// Recebimento que cairia em sábado ou domingo passa para segunda.
  final bool businessDaysOnly;

  BasisPoints mdrFor(int installments) =>
      switch (MdrTier.forInstallments(installments)) {
        MdrTier.oneShot => mdrOneShot,
        MdrTier.upToSix => mdrUpToSix,
        MdrTier.upToTwelve => mdrUpToTwelve,
      };

  FeeTable copyWith({
    BasisPoints? mdrOneShot,
    BasisPoints? mdrUpToSix,
    BasisPoints? mdrUpToTwelve,
    BasisPoints? anticipationMonthly,
    BasisPoints? buyerInterestMonthly,
    bool? businessDaysOnly,
  }) => FeeTable(
    mdrOneShot: mdrOneShot ?? this.mdrOneShot,
    mdrUpToSix: mdrUpToSix ?? this.mdrUpToSix,
    mdrUpToTwelve: mdrUpToTwelve ?? this.mdrUpToTwelve,
    anticipationMonthly: anticipationMonthly ?? this.anticipationMonthly,
    buyerInterestMonthly: buyerInterestMonthly ?? this.buyerInterestMonthly,
    businessDaysOnly: businessDaysOnly ?? this.businessDaysOnly,
  );

  /// Primeiro campo fora da faixa, ou `null` se a tabela é válida.
  FeeField? firstInvalidField() {
    for (final field in FeeField.values) {
      final value = field.read(this).value;
      if (value < 0 || value > field.max.value) return field;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    mdrOneShot,
    mdrUpToSix,
    mdrUpToTwelve,
    anticipationMonthly,
    buyerInterestMonthly,
    businessDaysOnly,
  ];
}

enum FeeField {
  mdrOneShot,
  mdrUpToSix,
  mdrUpToTwelve,
  anticipationMonthly,
  buyerInterestMonthly;

  BasisPoints get max => switch (this) {
    mdrOneShot || mdrUpToSix || mdrUpToTwelve => FeeTable.maxMdr,
    anticipationMonthly => FeeTable.maxAnticipationMonthly,
    buyerInterestMonthly => FeeTable.maxBuyerInterestMonthly,
  };

  BasisPoints read(FeeTable table) => switch (this) {
    mdrOneShot => table.mdrOneShot,
    mdrUpToSix => table.mdrUpToSix,
    mdrUpToTwelve => table.mdrUpToTwelve,
    anticipationMonthly => table.anticipationMonthly,
    buyerInterestMonthly => table.buyerInterestMonthly,
  };

  FeeTable write(FeeTable table, BasisPoints value) => switch (this) {
    mdrOneShot => table.copyWith(mdrOneShot: value),
    mdrUpToSix => table.copyWith(mdrUpToSix: value),
    mdrUpToTwelve => table.copyWith(mdrUpToTwelve: value),
    anticipationMonthly => table.copyWith(anticipationMonthly: value),
    buyerInterestMonthly => table.copyWith(buyerInterestMonthly: value),
  };
}
