import 'package:flutter_test/flutter_test.dart';
import 'package:installments/core/format/cents_input_formatter.dart';
import 'package:installments/core/format/formatters.dart';
import 'package:installments/core/money/basis_points.dart';
import 'package:installments/core/money/money.dart';
import 'package:installments/core/time/calendar_date.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  String clean(String s) => s.replaceAll(' ', ' ');

  test('moeda pt-BR', () {
    expect(clean(AppFormat.money(const Money(123456789))), r'R$ 1.234.567,89');
    expect(clean(AppFormat.money(const Money(5))), r'R$ 0,05');
    expect(AppFormat.moneyPlain(const Money(150000)), '1.500,00');
  });

  test('percentual e data', () {
    expect(AppFormat.percent(const BasisPoints(299)), '2,99%');
    expect(AppFormat.date(CalendarDate(2026, 2, 14)), '14/02/2026');
  });

  group('CentsInputFormatter', () {
    const formatter = CentsInputFormatter();

    TextEditingValue type(String text) => formatter.formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(text: text),
    );

    test('dígitos entram pela direita', () {
      expect(type('1').text, '0,01');
      expect(type('15').text, '0,15');
      expect(type('150000').text, '1.500,00');
    });

    test('ignora o que não é dígito e põe o cursor no fim', () {
      final value = type('1.5a00,00');
      expect(value.text, '1.500,00');
      expect(value.selection.baseOffset, value.text.length);
    });

    test('apagar tudo esvazia', () {
      expect(type('').text, '');
    });

    test('passar do limite de dígitos mantém o valor anterior', () {
      const previous = TextEditingValue(text: '1,00');
      final value = formatter.formatEditUpdate(
        previous,
        const TextEditingValue(text: '123456789012'),
      );
      expect(value, previous);
    });

    test('parse lê centavos do texto formatado', () {
      expect(CentsInputFormatter.parse('1.500,00'), const Money(150000));
      expect(CentsInputFormatter.parse(''), Money.zero);
    });
  });
}
