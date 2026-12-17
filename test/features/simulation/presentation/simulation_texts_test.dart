import 'package:flutter_test/flutter_test.dart';
import 'package:installments/core/money/money.dart';
import 'package:installments/features/fees/domain/fee_table.dart';
import 'package:installments/features/simulation/domain/interest_payer.dart';
import 'package:installments/features/simulation/domain/simulation_input.dart';
import 'package:installments/features/simulation/domain/simulation_result.dart';
import 'package:installments/features/simulation/domain/simulator.dart';
import 'package:installments/features/simulation/presentation/simulation_texts.dart';

import '../../../helpers/fixtures.dart';

void main() {
  SimulationResult run(SimulationInput input) => (const Simulator().simulate(
    input: input,
    fees: FeeTable.standard,
    saleDate: saleDate,
  ) as Simulated).result;

  String clean(String s) => s.replaceAll(' ', ' ');

  test('linha de parcelas iguais', () {
    expect(
      clean(SimulationTexts.installmentsLine(run(input(installments: 4)))),
      r'4x de R$ 250,00',
    );
  });

  test('linha com primeira parcela diferente', () {
    expect(
      clean(SimulationTexts.installmentsLine(run(input(installments: 12)))),
      r'1x de R$ 83,37 + 11x de R$ 83,33',
    );
  });

  test('texto para o comprador não mostra taxas do lojista', () {
    final text = clean(
      SimulationTexts.shareForBuyer(
        run(input(installments: 12, payer: InterestPayer.buyer)),
      ),
    );
    expect(text, contains(r'Total a pagar: R$ 1.204,83'));
    expect(text, contains(r'Juros: R$ 204,83'));
    expect(text, isNot(contains('MDR')));
    expect(text, isNot(contains('recebe')));
  });

  test('texto sem juros', () {
    final text = SimulationTexts.shareForBuyer(run(input(installments: 3)));
    expect(text, contains('Sem juros'));
  });

  test('mensagens de erro citam o limite', () {
    expect(
      clean(SimulationTexts.inputError(const AmountBelowMinimum(Money(100)))),
      contains(r'R$ 1,00'),
    );
    expect(
      SimulationTexts.inputError(const InstallmentsOutOfRange(13)),
      contains('12'),
    );
    expect(
      clean(
        SimulationTexts.inputError(const AmountAboveMaximum(Money(100000000))),
      ),
      contains(r'R$ 1.000.000,00'),
    );
    expect(
      clean(
        SimulationTexts.inputError(const InstallmentBelowMinimum(Money(500))),
      ),
      contains(r'R$ 5,00'),
    );
  });
}
