import 'package:equatable/equatable.dart';
import 'package:installments/core/money/basis_points.dart';
import 'package:installments/core/money/money.dart';
import 'package:installments/core/money/rounding.dart';
import 'package:installments/core/time/calendar_date.dart';
import 'package:installments/features/fees/domain/fee_table.dart';
import 'package:installments/features/simulation/domain/interest_payer.dart';
import 'package:installments/features/simulation/domain/price_table.dart';
import 'package:installments/features/simulation/domain/settlement_calendar.dart';
import 'package:installments/features/simulation/domain/simulation_input.dart';
import 'package:installments/features/simulation/domain/simulation_result.dart';

sealed class SimulationOutcome extends Equatable {
  const SimulationOutcome();
}

final class Simulated extends SimulationOutcome {
  const Simulated(this.result);
  final SimulationResult result;
  @override
  List<Object?> get props => [result];
}

final class Rejected extends SimulationOutcome {
  const Rejected(this.error);
  final InputError error;
  @override
  List<Object?> get props => [error];
}

final class Simulator {
  const Simulator();

  static const daysBetweenInstallments = 30;
  static const anticipationLeadDays = 1;
  static const daysPerMonth = 30;

  SimulationOutcome simulate({
    required SimulationInput input,
    required FeeTable fees,
    required CalendarDate saleDate,
  }) {
    if (input.validate() case final error?) return Rejected(error);

    final calendar = fees.businessDaysOnly
        ? const WeekdaysCalendar()
        : const CalendarDaysCalendar();
    final n = input.installments;

    // 1x é venda à vista: não há prazo, então não há juros a repassar.
    final buyerTotal = switch (input.payer) {
      InterestPayer.buyer when n > 1 => priceTableTotal(
        principal: input.amount,
        monthlyRate: fees.buyerInterestMonthly,
        installments: n,
      ),
      _ => input.amount,
    };

    final mdrRate = fees.mdrFor(n);
    final installmentValues = buyerTotal.split(n);
    final mdrShares = _percentOf(buyerTotal, mdrRate).split(n);
    final anticipationDate = calendar.settlementDayFor(
      saleDate.addDays(anticipationLeadDays),
    );

    final receivables = [
      for (var i = 0; i < n; i++)
        _receivable(
          number: i + 1,
          gross: installmentValues[i],
          mdr: mdrShares[i],
          dueDate: calendar.settlementDayFor(
            saleDate.addDays(daysBetweenInstallments * (i + 1)),
          ),
          anticipationDate: input.anticipate ? anticipationDate : null,
          anticipationRate: fees.anticipationMonthly,
        ),
    ];

    return Simulated(
      SimulationResult(
        input: input,
        saleDate: saleDate,
        mdrRate: mdrRate,
        buyerTotal: buyerTotal,
        installmentValues: List.unmodifiable(installmentValues),
        receivables: List.unmodifiable(receivables),
      ),
    );
  }

  /// Uma simulação para cada quantidade de parcelas, de 1x a 12x.
  List<SimulationOutcome> compareAll({
    required SimulationInput input,
    required FeeTable fees,
    required CalendarDate saleDate,
  }) => [
    for (var n = 1; n <= SimulationInput.maxInstallments; n++)
      simulate(
        input: input.copyWith(installments: n),
        fees: fees,
        saleDate: saleDate,
      ),
  ];

  Receivable _receivable({
    required int number,
    required Money gross,
    required Money mdr,
    required CalendarDate dueDate,
    required CalendarDate? anticipationDate,
    required BasisPoints anticipationRate,
  }) {
    if (anticipationDate == null) {
      return Receivable(
        number: number,
        dueDate: dueDate,
        settlementDate: dueDate,
        gross: gross,
        mdr: mdr,
        anticipationDiscount: Money.zero,
      );
    }
    final net = gross - mdr;
    final days = anticipationDate.daysUntil(dueDate);
    // Desconto simples, pró-rata por dia sobre um mês comercial de 30 dias.
    final discount = Money(
      divideRoundHalfUp(
        net.asBigInt * anticipationRate.asBigInt * BigInt.from(days),
        BigInt.from(BasisPoints.scale * daysPerMonth),
      ).toInt(),
    );
    return Receivable(
      number: number,
      dueDate: dueDate,
      settlementDate: anticipationDate,
      gross: gross,
      mdr: mdr,
      anticipationDiscount: discount.clamp(Money.zero, net),
    );
  }

  Money _percentOf(Money amount, BasisPoints rate) => Money(
    divideRoundHalfUp(
      amount.asBigInt * rate.asBigInt,
      BigInt.from(BasisPoints.scale),
    ).toInt(),
  );
}
