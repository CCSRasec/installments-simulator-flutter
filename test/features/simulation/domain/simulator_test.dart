import 'package:flutter_test/flutter_test.dart';
import 'package:installments/core/money/basis_points.dart';
import 'package:installments/core/money/money.dart';
import 'package:installments/core/time/calendar_date.dart';
import 'package:installments/features/fees/domain/fee_table.dart';
import 'package:installments/features/simulation/domain/interest_payer.dart';
import 'package:installments/features/simulation/domain/simulation_input.dart';
import 'package:installments/features/simulation/domain/simulation_result.dart';
import 'package:installments/features/simulation/domain/simulator.dart';

import '../../../helpers/fixtures.dart';

void main() {
  const simulator = Simulator();
  const fees = FeeTable.standard;

  SimulationResult run(SimulationInput input, {FeeTable fees = fees}) {
    final outcome = simulator.simulate(
      input: input,
      fees: fees,
      saleDate: saleDate,
    );
    return switch (outcome) {
      Simulated(:final result) => result,
      Rejected(:final error) => fail('rejeitada: $error'),
    };
  }

  group('lojista assume os juros', () {
    test('1x: MDR à vista, recebe em D+30', () {
      final r = run(input());
      expect(r.buyerTotal, const Money(100000));
      expect(r.installmentValues, [const Money(100000)]);
      expect(r.mdrRate, fees.mdrOneShot);
      expect(r.mdrTotal, const Money(2990));
      expect(r.merchantNet, const Money(97010));
      expect(r.interest, Money.zero);
      expect(r.receivables.single.dueDate, CalendarDate(2026, 2, 14));
      expect(r.receivables.single.settlementDate, CalendarDate(2026, 2, 14));
    });

    test('12x: sobra de centavos na primeira parcela e no primeiro MDR', () {
      final r = run(input(installments: 12));
      expect(r.buyerTotal, const Money(100000));
      expect(r.firstInstallment, const Money(8337));
      expect(r.regularInstallment, const Money(8333));
      expect(r.hasUnevenFirstInstallment, isTrue);
      expect(r.mdrRate, fees.mdrUpToTwelve);
      expect(r.receivables.first.mdr, const Money(338));
      expect(r.receivables.last.mdr, const Money(332));
      expect(r.mdrTotal, const Money(3990));
      expect(r.merchantNet, const Money(96010));
      expect(r.merchantCostBasisPoints, 399);
    });

    test('faixa de MDR muda em 2x e em 7x', () {
      expect(run(input(installments: 2)).mdrRate, fees.mdrUpToSix);
      expect(run(input(installments: 6)).mdrRate, fees.mdrUpToSix);
      expect(run(input(installments: 7)).mdrRate, fees.mdrUpToTwelve);
    });

    test('parcelas vencem de 30 em 30 dias corridos', () {
      final r = run(input(installments: 3));
      expect(r.receivables.map((e) => e.dueDate.toIso()), [
        '2026-02-14',
        '2026-03-16',
        '2026-04-15',
      ]);
    });
  });

  group('comprador paga os juros', () {
    test('12x pela Tabela Price; MDR incide sobre o total cobrado', () {
      final r = run(input(installments: 12, payer: InterestPayer.buyer));
      expect(r.buyerTotal, const Money(120483));
      expect(r.interest, const Money(20483));
      expect(r.firstInstallment, const Money(10043));
      expect(r.regularInstallment, const Money(10040));
      expect(r.mdrTotal, const Money(4807));
      expect(r.merchantNet, const Money(115676));
      expect(r.merchantCostBasisPoints, -1568);
    });

    test('1x é à vista: sem juros mesmo com o comprador pagando', () {
      final r = run(input(payer: InterestPayer.buyer));
      expect(r.buyerTotal, const Money(100000));
      expect(r.interest, Money.zero);
    });

    test('taxa de juros zero: comprador paga o à vista', () {
      final r = run(
        input(installments: 6, payer: InterestPayer.buyer),
        fees: fees.copyWith(buyerInterestMonthly: BasisPoints.zero),
      );
      expect(r.buyerTotal, const Money(100000));
    });
  });

  group('antecipação', () {
    test('2x antecipado em D+1 com desconto pró-rata por dia', () {
      final r = run(input(installments: 2, anticipate: true));
      final [first, second] = r.receivables;
      expect(first.settlementDate, CalendarDate(2026, 1, 16));
      expect(second.settlementDate, CalendarDate(2026, 1, 16));
      expect(first.dueDate, CalendarDate(2026, 2, 14));
      expect(second.dueDate, CalendarDate(2026, 3, 16));
      expect(first.mdr, const Money(1745));
      // 48.255 · 1,99% · 29/30 = 928,27 → 928
      expect(first.anticipationDiscount, const Money(928));
      // 48.255 · 1,99% · 59/30 = 1.888,54 → 1.889
      expect(second.anticipationDiscount, const Money(1889));
      expect(r.anticipationTotal, const Money(2817));
      expect(r.merchantNet, const Money(93693));
    });

    test('sem antecipação não há desconto', () {
      final r = run(input(installments: 2));
      expect(r.anticipationTotal, Money.zero);
    });

    test('taxa de antecipação zero: recebe antes sem desconto', () {
      final r = run(
        input(installments: 12, anticipate: true),
        fees: fees.copyWith(anticipationMonthly: BasisPoints.zero),
      );
      expect(r.anticipationTotal, Money.zero);
      expect(r.merchantNet, const Money(96010));
    });

    test('desconto nunca passa do líquido da parcela', () {
      final r = run(
        input(installments: 12, anticipate: true),
        fees: fees.copyWith(
          mdrUpToTwelve: BasisPoints.zero,
          anticipationMonthly: const BasisPoints(9999),
        ),
      );
      expect(r.receivables.every((e) => !e.net.isNegative), isTrue);
      expect(r.receivables.last.net, Money.zero);
    });
  });

  group('dias úteis', () {
    final businessDays = fees.copyWith(businessDaysOnly: true);

    test('vencimento no sábado passa para segunda', () {
      final r = run(input(), fees: businessDays);
      expect(r.receivables.single.dueDate, CalendarDate(2026, 2, 16));
    });

    test('antecipação conta os dias até a data ajustada', () {
      final calendarDays = run(input(anticipate: true));
      final weekdays = run(input(anticipate: true), fees: businessDays);
      expect(
        weekdays.anticipationTotal > calendarDays.anticipationTotal,
        isTrue,
      );
    });

    test('antecipação numa sexta cai na segunda', () {
      final friday = CalendarDate(2026, 1, 16);
      final outcome = simulator.simulate(
        input: input(anticipate: true),
        fees: businessDays,
        saleDate: friday,
      );
      final result = (outcome as Simulated).result;
      expect(
        result.receivables.single.settlementDate,
        CalendarDate(2026, 1, 19),
      );
    });
  });

  group('invariantes de centavos', () {
    for (final payer in InterestPayer.values) {
      for (final anticipate in [false, true]) {
        test('${payer.name}, antecipa=$anticipate: soma fecha em 1x..12x', () {
          for (var n = 1; n <= 12; n++) {
            final r = run(
              input(
                cents: 123457,
                installments: n,
                payer: payer,
                anticipate: anticipate,
              ),
            );
            expect(r.installmentValues.sum(), r.buyerTotal, reason: '${n}x');
            expect(
              r.receivables.map((e) => e.gross).sum(),
              r.buyerTotal,
              reason: '${n}x',
            );
            expect(
              r.merchantNet,
              r.buyerTotal - r.mdrTotal - r.anticipationTotal,
              reason: '${n}x',
            );
          }
        });
      }
    }
  });

  test('entrada inválida é rejeitada com o motivo', () {
    final outcome = simulator.simulate(
      input: input(cents: 50),
      fees: fees,
      saleDate: saleDate,
    );
    expect(outcome, const Rejected(AmountBelowMinimum(Money(100))));
  });

  test('compareAll devolve 1x a 12x e rejeita o que fere a parcela mínima', () {
    final outcomes = simulator.compareAll(
      input: input(cents: 3000, installments: 2),
      fees: fees,
      saleDate: saleDate,
    );
    expect(outcomes, hasLength(12));
    expect(outcomes.take(6), everyElement(isA<Simulated>()));
    expect(outcomes.skip(6), everyElement(isA<Rejected>()));
    final third = (outcomes[2] as Simulated).result;
    expect(third.input.installments, 3);
  });
}
