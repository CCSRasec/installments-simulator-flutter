import 'package:installments/core/money/money.dart';
import 'package:installments/features/simulation/domain/interest_payer.dart';
import 'package:installments/features/simulation/domain/simulation_input.dart';

/// Converte a simulação em query string e de volta. Assim a tela de resultado
/// é um link que se reabre sozinho, sem depender de objeto em memória.
abstract final class SimulationQuery {
  static const Map<InterestPayer, String> _payerNames = {
    InterestPayer.merchant: 'lojista',
    InterestPayer.buyer: 'comprador',
  };

  static Map<String, String> encode(SimulationInput input) => {
    'valor': input.amount.cents.toString(),
    'parcelas': input.installments.toString(),
    'juros': _payerNames[input.payer]!,
    'antecipar': input.anticipate ? '1' : '0',
  };

  /// `null` para qualquer parâmetro ausente, malformado ou fora das regras.
  static SimulationInput? decode(Map<String, String> query) {
    final amount = int.tryParse(query['valor'] ?? '');
    final installments = int.tryParse(query['parcelas'] ?? '');
    final payer = _payerNames.entries
        .where((e) => e.value == query['juros'])
        .map((e) => e.key)
        .firstOrNull;
    final anticipate = switch (query['antecipar']) {
      '1' => true,
      '0' => false,
      _ => null,
    };
    if (amount == null ||
        installments == null ||
        payer == null ||
        anticipate == null) {
      return null;
    }
    final input = SimulationInput(
      amount: Money(amount),
      installments: installments,
      payer: payer,
      anticipate: anticipate,
    );
    return input.validate() == null ? input : null;
  }
}
