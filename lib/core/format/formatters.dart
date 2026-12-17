import 'package:installments/core/money/basis_points.dart';
import 'package:installments/core/money/money.dart';
import 'package:installments/core/time/calendar_date.dart';
import 'package:intl/intl.dart';

/// Formatação pt-BR num só lugar. Datas precisam de
/// `initializeDateFormatting('pt_BR')` antes do primeiro uso.
abstract final class AppFormat {
  static const locale = 'pt_BR';

  static final _currency = NumberFormat.currency(
    locale: locale,
    symbol: r'R$',
    decimalDigits: 2,
  );
  static final _plain = NumberFormat.decimalPatternDigits(
    locale: locale,
    decimalDigits: 2,
  );

  // NumberFormat recebe num; dividir por 100 aqui é só para exibir, o valor
  // de origem continua inteiro.
  static String money(Money value) => _currency.format(value.cents / 100);

  /// "1.234,56", sem símbolo: o texto do campo de valor.
  static String moneyPlain(Money value) => _plain.format(value.cents / 100);

  static String percent(BasisPoints rate) => '${rate.toPercentText()}%';

  static String date(CalendarDate date) =>
      DateFormat('dd/MM/yyyy', locale).format(date.utcMidnight);

  static String dateTime(DateTime instant) =>
      DateFormat("dd/MM/yyyy 'às' HH:mm", locale).format(instant.toLocal());
}
