import 'package:installments/core/time/calendar_date.dart';

/// Decide em que dia um recebimento realmente cai.
abstract interface class SettlementCalendar {
  CalendarDate settlementDayFor(CalendarDate scheduled);
}

final class CalendarDaysCalendar implements SettlementCalendar {
  const CalendarDaysCalendar();

  @override
  CalendarDate settlementDayFor(CalendarDate scheduled) => scheduled;
}

/// Pula sábado e domingo. Feriados ficam de fora de propósito: dependem de
/// município e mudam todo ano (ADR 0005).
final class WeekdaysCalendar implements SettlementCalendar {
  const WeekdaysCalendar();

  @override
  CalendarDate settlementDayFor(CalendarDate scheduled) =>
      switch (scheduled.weekday) {
        DateTime.saturday => scheduled.addDays(2),
        DateTime.sunday => scheduled.addDays(1),
        _ => scheduled,
      };
}
