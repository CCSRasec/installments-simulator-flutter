/// Data sem hora, guardada como meia-noite UTC.
///
/// Somar dias em UTC nunca cruza horário de verão, então "D+30" é sempre 30
/// dias de calendário, em qualquer fuso do aparelho.
extension type const CalendarDate._(DateTime utcMidnight) {
  CalendarDate(int year, int month, int day)
    : utcMidnight = DateTime.utc(year, month, day);

  /// Pega o dia de calendário que o usuário está vendo no fuso dele.
  factory CalendarDate.fromLocal(DateTime instant) {
    final local = instant.toLocal();
    return CalendarDate(local.year, local.month, local.day);
  }

  int get year => utcMidnight.year;
  int get month => utcMidnight.month;
  int get day => utcMidnight.day;
  int get weekday => utcMidnight.weekday;

  CalendarDate addDays(int days) =>
      CalendarDate._(utcMidnight.add(Duration(days: days)));

  int daysUntil(CalendarDate other) =>
      other.utcMidnight.difference(utcMidnight).inDays;

  String toIso() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';
}
