import 'package:flutter/services.dart';
import 'package:installments/core/format/formatters.dart';
import 'package:installments/core/money/money.dart';

/// Campo de valor estilo maquininha: cada dígito entra pela direita
/// ("1" → 0,01; "15" → 0,15; "1500" → 15,00).
final class CentsInputFormatter extends TextInputFormatter {
  const CentsInputFormatter({this.maxDigits = 11});

  final int maxDigits;

  static Money parse(String text) {
    final digits = text.replaceAll(RegExp(r'\D'), '');
    return digits.isEmpty ? Money.zero : Money(int.parse(digits));
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > maxDigits) return oldValue;
    if (digits.isEmpty) return TextEditingValue.empty;
    final text = AppFormat.moneyPlain(Money(int.parse(digits)));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
