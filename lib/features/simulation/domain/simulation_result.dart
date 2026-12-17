import 'package:equatable/equatable.dart';
import 'package:installments/core/money/basis_points.dart';
import 'package:installments/core/money/money.dart';
import 'package:installments/core/time/calendar_date.dart';
import 'package:installments/features/simulation/domain/simulation_input.dart';

/// Uma parcela do ponto de vista do lojista.
final class Receivable extends Equatable {
  const Receivable({
    required this.number,
    required this.dueDate,
    required this.settlementDate,
    required this.gross,
    required this.mdr,
    required this.anticipationDiscount,
  });

  final int number;

  /// Quando a parcela seria paga sem antecipação (D+30 · número).
  final CalendarDate dueDate;

  /// Quando o dinheiro entra de fato: [dueDate] ou a data da antecipação.
  final CalendarDate settlementDate;

  final Money gross;
  final Money mdr;
  final Money anticipationDiscount;

  Money get net => gross - mdr - anticipationDiscount;

  @override
  List<Object?> get props => [
    number,
    dueDate,
    settlementDate,
    gross,
    mdr,
    anticipationDiscount,
  ];
}

final class SimulationResult extends Equatable {
  const SimulationResult({
    required this.input,
    required this.saleDate,
    required this.mdrRate,
    required this.buyerTotal,
    required this.installmentValues,
    required this.receivables,
  });

  final SimulationInput input;
  final CalendarDate saleDate;
  final BasisPoints mdrRate;

  /// O que sai do bolso do comprador, somando todas as parcelas.
  final Money buyerTotal;

  /// Valores das parcelas do comprador; a primeira pode ter centavos a mais.
  final List<Money> installmentValues;

  final List<Receivable> receivables;

  Money get firstInstallment => installmentValues.first;

  Money get regularInstallment => installmentValues.last;

  bool get hasUnevenFirstInstallment => firstInstallment != regularInstallment;

  Money get interest => buyerTotal - input.amount;

  Money get mdrTotal => receivables.map((r) => r.mdr).sum();

  Money get anticipationTotal =>
      receivables.map((r) => r.anticipationDiscount).sum();

  Money get merchantNet => receivables.map((r) => r.net).sum();

  /// Quanto do preço à vista ficou em taxas, em pontos-base. Negativo quando
  /// os juros cobrados do comprador passam do custo do lojista.
  int get merchantCostBasisPoints {
    final cost = input.amount.cents - merchantNet.cents;
    final scaled = cost * BasisPoints.scale;
    final half = input.amount.cents ~/ 2;
    return cost >= 0
        ? (scaled + half) ~/ input.amount.cents
        : -((-scaled + half) ~/ input.amount.cents);
  }

  @override
  List<Object?> get props => [
    input,
    saleDate,
    mdrRate,
    buyerTotal,
    installmentValues,
    receivables,
  ];
}
