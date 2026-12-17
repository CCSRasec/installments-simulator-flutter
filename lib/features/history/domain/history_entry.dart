import 'package:equatable/equatable.dart';
import 'package:installments/core/money/money.dart';
import 'package:installments/features/simulation/domain/simulation_input.dart';
import 'package:installments/features/simulation/domain/simulation_result.dart';

/// Retrato de uma simulação: os totais ficam gravados como foram calculados,
/// mesmo que a tabela de taxas mude depois.
final class HistoryEntry extends Equatable {
  const HistoryEntry({
    required this.createdAt,
    required this.input,
    required this.buyerTotal,
    required this.merchantNet,
    required this.regularInstallment,
  });

  factory HistoryEntry.fromResult(
    SimulationResult result,
    DateTime createdAt,
  ) => HistoryEntry(
    createdAt: createdAt.toUtc(),
    input: result.input,
    buyerTotal: result.buyerTotal,
    merchantNet: result.merchantNet,
    regularInstallment: result.regularInstallment,
  );

  final DateTime createdAt;
  final SimulationInput input;
  final Money buyerTotal;
  final Money merchantNet;
  final Money regularInstallment;

  @override
  List<Object?> get props => [
    createdAt,
    input,
    buyerTotal,
    merchantNet,
    regularInstallment,
  ];
}
