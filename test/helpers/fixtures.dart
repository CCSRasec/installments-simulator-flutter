import 'package:installments/core/money/money.dart';
import 'package:installments/core/time/calendar_date.dart';
import 'package:installments/features/simulation/domain/interest_payer.dart';
import 'package:installments/features/simulation/domain/simulation_input.dart';

/// Quinta-feira, 15/01/2026, 13:00 UTC (10:00 em São Paulo).
final fixedNow = DateTime.utc(2026, 1, 15, 13);
DateTime fixedClock() => fixedNow;

final saleDate = CalendarDate(2026, 1, 15);

SimulationInput input({
  int cents = 100000,
  int installments = 1,
  InterestPayer payer = InterestPayer.merchant,
  bool anticipate = false,
}) => SimulationInput(
  amount: Money(cents),
  installments: installments,
  payer: payer,
  anticipate: anticipate,
);
