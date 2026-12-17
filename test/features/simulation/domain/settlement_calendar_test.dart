import 'package:flutter_test/flutter_test.dart';
import 'package:installments/core/time/calendar_date.dart';
import 'package:installments/features/simulation/domain/settlement_calendar.dart';

void main() {
  const weekdays = WeekdaysCalendar();

  test('sábado e domingo vão para segunda', () {
    expect(
      weekdays.settlementDayFor(CalendarDate(2026, 2, 14)),
      CalendarDate(2026, 2, 16),
    );
    expect(
      weekdays.settlementDayFor(CalendarDate(2026, 2, 15)),
      CalendarDate(2026, 2, 16),
    );
  });

  test('dia útil fica onde está', () {
    for (var day = 9; day <= 13; day++) {
      final date = CalendarDate(2026, 2, day);
      expect(weekdays.settlementDayFor(date), date);
    }
  });

  test('dias corridos nunca mudam a data', () {
    final saturday = CalendarDate(2026, 2, 14);
    expect(const CalendarDaysCalendar().settlementDayFor(saturday), saturday);
  });
}
