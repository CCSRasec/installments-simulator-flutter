import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:installments/core/money/money.dart';
import 'package:installments/core/time/calendar_date.dart';
import 'package:installments/core/time/clock.dart';
import 'package:installments/features/fees/domain/fee_table.dart';
import 'package:installments/features/simulation/domain/interest_payer.dart';
import 'package:installments/features/simulation/domain/simulation_input.dart';
import 'package:installments/features/simulation/domain/simulator.dart';

final class SimulatorState extends Equatable {
  const SimulatorState({
    required this.input,
    required this.fees,
    required this.outcome,
  });

  final SimulationInput input;
  final FeeTable fees;
  final SimulationOutcome outcome;

  /// Nada digitado ainda: a tela mostra orientação, não erro.
  bool get isPristine => input.amount == Money.zero;

  int get maxInstallments => SimulationInput.maxInstallmentsFor(input.amount);

  @override
  List<Object?> get props => [input, fees, outcome];
}

/// Recalcula a cada mudança do formulário: a conta é síncrona e barata
/// (12 parcelas no máximo), então não há debounce nem estado de carregando.
final class SimulatorCubit extends Cubit<SimulatorState> {
  SimulatorCubit({
    required Simulator simulator,
    required Clock clock,
    FeeTable fees = FeeTable.standard,
  }) : _simulator = simulator,
       _clock = clock,
       super(_compute(simulator, clock, _initialInput, fees));

  static const _initialInput = SimulationInput(
    amount: Money.zero,
    installments: 1,
    payer: InterestPayer.merchant,
    anticipate: false,
  );

  final Simulator _simulator;
  final Clock _clock;

  void amountChanged(Money amount) {
    final max = SimulationInput.maxInstallmentsFor(amount);
    final installments = state.input.installments.clamp(1, max);
    _update(state.input.copyWith(amount: amount, installments: installments));
  }

  void installmentsChanged(int installments) =>
      _update(state.input.copyWith(installments: installments));

  void payerChanged(InterestPayer payer) =>
      _update(state.input.copyWith(payer: payer));

  void anticipateChanged({required bool anticipate}) =>
      _update(state.input.copyWith(anticipate: anticipate));

  void feesChanged(FeeTable fees) =>
      emit(_compute(_simulator, _clock, state.input, fees));

  void restore(SimulationInput input) => _update(input);

  void _update(SimulationInput input) =>
      emit(_compute(_simulator, _clock, input, state.fees));

  static SimulatorState _compute(
    Simulator simulator,
    Clock clock,
    SimulationInput input,
    FeeTable fees,
  ) => SimulatorState(
    input: input,
    fees: fees,
    outcome: simulator.simulate(
      input: input,
      fees: fees,
      saleDate: CalendarDate.fromLocal(clock()),
    ),
  );
}
