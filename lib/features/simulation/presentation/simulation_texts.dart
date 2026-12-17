import 'package:installments/core/format/formatters.dart';
import 'package:installments/features/simulation/domain/interest_payer.dart';
import 'package:installments/features/simulation/domain/simulation_input.dart';
import 'package:installments/features/simulation/domain/simulation_result.dart';

abstract final class SimulationTexts {
  static String inputError(InputError error) => switch (error) {
    AmountBelowMinimum(:final minimum) =>
      'Informe um valor de pelo menos ${AppFormat.money(minimum)}.',
    AmountAboveMaximum(:final maximum) =>
      'O valor máximo é ${AppFormat.money(maximum)}.',
    InstallmentsOutOfRange() =>
      'Escolha de 1 a ${SimulationInput.maxInstallments} parcelas.',
    InstallmentBelowMinimum(:final minimumInstallment) =>
      'Cada parcela precisa ter pelo menos '
          '${AppFormat.money(minimumInstallment)}.',
  };

  static String payer(InterestPayer payer) => switch (payer) {
    InterestPayer.merchant => 'Lojista assume',
    InterestPayer.buyer => 'Comprador paga',
  };

  /// "10x de R$ 150,00" ou "1x de R$ 150,05 + 9x de R$ 150,00".
  static String installmentsLine(SimulationResult result) {
    final n = result.input.installments;
    if (!result.hasUnevenFirstInstallment) {
      return '${n}x de ${AppFormat.money(result.regularInstallment)}';
    }
    return '1x de ${AppFormat.money(result.firstInstallment)} + '
        '${n - 1}x de ${AppFormat.money(result.regularInstallment)}';
  }

  /// Texto enviado ao comprador: só o que interessa a ele, sem as taxas do
  /// lojista.
  static String shareForBuyer(SimulationResult result) {
    final buffer = StringBuffer()
      ..writeln('Simulação de parcelamento')
      ..writeln('Valor à vista: ${AppFormat.money(result.input.amount)}')
      ..writeln('Parcelamento: ${installmentsLine(result)}')
      ..writeln('Total a pagar: ${AppFormat.money(result.buyerTotal)}');
    if (result.interest.cents > 0) {
      buffer.writeln('Juros: ${AppFormat.money(result.interest)}');
    } else {
      buffer.writeln('Sem juros');
    }
    return buffer.toString().trimRight();
  }
}
