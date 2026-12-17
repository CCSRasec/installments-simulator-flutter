import 'package:equatable/equatable.dart';
import 'package:installments/core/money/money.dart';
import 'package:installments/features/simulation/domain/interest_payer.dart';

final class SimulationInput extends Equatable {
  const SimulationInput({
    required this.amount,
    required this.installments,
    required this.payer,
    required this.anticipate,
  });

  static const minAmount = Money(100);
  static const maxAmount = Money(100000000);
  static const minInstallmentValue = Money(500);
  static const maxInstallments = 12;

  final Money amount;
  final int installments;
  final InterestPayer payer;
  final bool anticipate;

  /// Regra de parcela mínima vale sobre o preço à vista, antes dos juros:
  /// assim a lista de parcelas disponíveis não muda quando a taxa muda.
  InputError? validate() {
    if (amount < minAmount) return const AmountBelowMinimum(minAmount);
    if (amount > maxAmount) return const AmountAboveMaximum(maxAmount);
    if (installments < 1 || installments > maxInstallments) {
      return InstallmentsOutOfRange(installments);
    }
    if (installments > 1 && amount < minInstallmentValue * installments) {
      return const InstallmentBelowMinimum(minInstallmentValue);
    }
    return null;
  }

  /// Maior número de parcelas que respeita a parcela mínima para [amount].
  static int maxInstallmentsFor(Money amount) {
    final byMinimum = amount.cents ~/ minInstallmentValue.cents;
    return byMinimum.clamp(1, maxInstallments);
  }

  SimulationInput copyWith({
    Money? amount,
    int? installments,
    InterestPayer? payer,
    bool? anticipate,
  }) => SimulationInput(
    amount: amount ?? this.amount,
    installments: installments ?? this.installments,
    payer: payer ?? this.payer,
    anticipate: anticipate ?? this.anticipate,
  );

  @override
  List<Object?> get props => [amount, installments, payer, anticipate];
}

sealed class InputError extends Equatable {
  const InputError();
}

final class AmountBelowMinimum extends InputError {
  const AmountBelowMinimum(this.minimum);
  final Money minimum;
  @override
  List<Object?> get props => [minimum];
}

final class AmountAboveMaximum extends InputError {
  const AmountAboveMaximum(this.maximum);
  final Money maximum;
  @override
  List<Object?> get props => [maximum];
}

final class InstallmentsOutOfRange extends InputError {
  const InstallmentsOutOfRange(this.installments);
  final int installments;
  @override
  List<Object?> get props => [installments];
}

final class InstallmentBelowMinimum extends InputError {
  const InstallmentBelowMinimum(this.minimumInstallment);
  final Money minimumInstallment;
  @override
  List<Object?> get props => [minimumInstallment];
}
