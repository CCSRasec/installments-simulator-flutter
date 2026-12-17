import 'package:flutter_test/flutter_test.dart';
import 'package:installments/core/time/calendar_date.dart';

void main() {
  test('somar dias atravessa mês e ano bissexto', () {
    expect(CalendarDate(2028, 2, 28).addDays(1).toIso(), '2028-02-29');
    expect(CalendarDate(2026, 12, 31).addDays(1).toIso(), '2027-01-01');
    expect(CalendarDate(2026, 1, 15).addDays(30).toIso(), '2026-02-14');
  });

  test('daysUntil conta dias de calendário', () {
    final start = CalendarDate(2026, 1, 16);
    expect(start.daysUntil(CalendarDate(2026, 2, 14)), 29);
    expect(start.daysUntil(start), 0);
  });

  test('fromLocal usa o dia que o usuário vê', () {
    final local = DateTime(2026, 3, 10, 23, 59);
    final date = CalendarDate.fromLocal(local);
    expect((date.year, date.month, date.day), (2026, 3, 10));
    expect(date.utcMidnight.isUtc, isTrue);
  });
}
