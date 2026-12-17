import 'package:flutter_test/flutter_test.dart';
import 'package:installments/core/money/money.dart';
import 'package:installments/features/simulation/domain/simulation_input.dart';

import '../../../helpers/fixtures.dart';

void main() {
  group('validate', () {
    test(r'valor mínimo de R$ 1,00 em 1x é aceito', () {
      expect(input(cents: 100).validate(), isNull);
    });

    test('abaixo do mínimo', () {
      expect(
        input(cents: 99).validate(),
        const AmountBelowMinimum(SimulationInput.minAmount),
      );
    });

    test('acima do máximo', () {
      expect(
        input(cents: 100000001).validate(),
        const AmountAboveMaximum(SimulationInput.maxAmount),
      );
      expect(input(cents: 100000000, installments: 12).validate(), isNull);
    });

    test('parcelas fora de 1 a 12', () {
      expect(
        input(installments: 0).validate(),
        const InstallmentsOutOfRange(0),
      );
      expect(
        input(installments: 13).validate(),
        const InstallmentsOutOfRange(13),
      );
    });

    test(r'parcela mínima de R$ 5,00: limite exato passa, um centavo não', () {
      expect(input(cents: 6000, installments: 12).validate(), isNull);
      expect(
        input(cents: 5999, installments: 12).validate(),
        const InstallmentBelowMinimum(SimulationInput.minInstallmentValue),
      );
    });

    test('parcela mínima não se aplica a 1x', () {
      expect(input(cents: 100).validate(), isNull);
    });
  });

  test('maxInstallmentsFor respeita parcela mínima e teto de 12', () {
    expect(SimulationInput.maxInstallmentsFor(Money.zero), 1);
    expect(SimulationInput.maxInstallmentsFor(const Money(999)), 1);
    expect(SimulationInput.maxInstallmentsFor(const Money(1000)), 2);
    expect(SimulationInput.maxInstallmentsFor(const Money(5999)), 11);
    expect(SimulationInput.maxInstallmentsFor(const Money(6000)), 12);
    expect(SimulationInput.maxInstallmentsFor(const Money(9999999)), 12);
  });
}
