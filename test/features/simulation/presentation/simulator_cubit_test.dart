import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:installments/core/money/basis_points.dart';
import 'package:installments/core/money/money.dart';
import 'package:installments/features/fees/domain/fee_table.dart';
import 'package:installments/features/simulation/domain/interest_payer.dart';
import 'package:installments/features/simulation/domain/simulation_input.dart';
import 'package:installments/features/simulation/domain/simulator.dart';
import 'package:installments/features/simulation/presentation/simulator_cubit.dart';

import '../../../helpers/fixtures.dart';

void main() {
  SimulatorCubit build() =>
      SimulatorCubit(simulator: const Simulator(), clock: fixedClock);

  Money netOf(SimulatorState state) => switch (state.outcome) {
    Simulated(:final result) => result.merchantNet,
    Rejected() => fail('esperava simulação'),
  };

  test('estado inicial: vazio, 1x, lojista, sem antecipar', () {
    final state = build().state;
    expect(state.isPristine, isTrue);
    expect(state.input.installments, 1);
    expect(state.input.payer, InterestPayer.merchant);
    expect(state.input.anticipate, isFalse);
    expect(state.outcome, isA<Rejected>());
    expect(state.fees, FeeTable.standard);
  });

  blocTest<SimulatorCubit, SimulatorState>(
    'digitar o valor recalcula na hora',
    build: build,
    act: (cubit) => cubit.amountChanged(const Money(100000)),
    verify: (cubit) {
      expect(cubit.state.isPristine, isFalse);
      expect(netOf(cubit.state), const Money(97010));
    },
  );

  blocTest<SimulatorCubit, SimulatorState>(
    'baixar o valor reduz as parcelas ao máximo permitido',
    build: build,
    act: (cubit) => cubit
      ..amountChanged(const Money(100000))
      ..installmentsChanged(12)
      ..amountChanged(const Money(2000)),
    verify: (cubit) {
      expect(cubit.state.input.installments, 4);
      expect(cubit.state.maxInstallments, 4);
      expect(cubit.state.outcome, isA<Simulated>());
    },
  );

  blocTest<SimulatorCubit, SimulatorState>(
    'parcelas, pagador e antecipação entram no cálculo',
    build: build,
    act: (cubit) => cubit
      ..amountChanged(const Money(100000))
      ..installmentsChanged(12)
      ..payerChanged(InterestPayer.buyer)
      ..anticipateChanged(anticipate: true),
    verify: (cubit) {
      final input = cubit.state.input;
      expect(input.installments, 12);
      expect(input.payer, InterestPayer.buyer);
      expect(input.anticipate, isTrue);
      final result = (cubit.state.outcome as Simulated).result;
      expect(result.buyerTotal, const Money(120483));
      expect(result.anticipationTotal > Money.zero, isTrue);
    },
  );

  blocTest<SimulatorCubit, SimulatorState>(
    'nova tabela de taxas refaz a conta com a mesma entrada',
    build: build,
    act: (cubit) => cubit
      ..amountChanged(const Money(100000))
      ..feesChanged(
        FeeTable.standard.copyWith(mdrOneShot: const BasisPoints(100)),
      ),
    verify: (cubit) => expect(netOf(cubit.state), const Money(99000)),
  );

  blocTest<SimulatorCubit, SimulatorState>(
    'restore traz a simulação do histórico inteira',
    build: build,
    act: (cubit) => cubit.restore(
      input(installments: 6, payer: InterestPayer.buyer, anticipate: true),
    ),
    expect: () => [
      isA<SimulatorState>().having(
        (s) => s.input,
        'input',
        input(installments: 6, payer: InterestPayer.buyer, anticipate: true),
      ),
    ],
  );

  blocTest<SimulatorCubit, SimulatorState>(
    'parcelas acima do limite viram erro de validação, não exceção',
    build: build,
    act: (cubit) => cubit
      ..amountChanged(const Money(1000))
      ..installmentsChanged(SimulationInput.maxInstallments),
    verify: (cubit) => expect(
      cubit.state.outcome,
      const Rejected(InstallmentBelowMinimum(Money(500))),
    ),
  );
}
