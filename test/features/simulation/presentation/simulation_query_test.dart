import 'package:flutter_test/flutter_test.dart';
import 'package:installments/features/simulation/domain/interest_payer.dart';
import 'package:installments/features/simulation/presentation/simulation_query.dart';

import '../../../helpers/fixtures.dart';

void main() {
  test('ida e volta preserva a simulação', () {
    for (final payer in InterestPayer.values) {
      for (final anticipate in [true, false]) {
        final original = input(
          cents: 123456,
          installments: 7,
          payer: payer,
          anticipate: anticipate,
        );
        expect(
          SimulationQuery.decode(SimulationQuery.encode(original)),
          original,
        );
      }
    }
  });

  test('parâmetros legíveis na URL', () {
    expect(SimulationQuery.encode(input(installments: 3, anticipate: true)), {
      'valor': '100000',
      'parcelas': '3',
      'juros': 'lojista',
      'antecipar': '1',
    });
  });

  final valid = {
    'valor': '100000',
    'parcelas': '3',
    'juros': 'comprador',
    'antecipar': '0',
  };

  for (final (name, change) in [
    ('sem valor', {'valor': ''}),
    ('valor não numérico', {'valor': 'mil'}),
    ('parcelas inválidas', {'parcelas': 'x'}),
    ('pagador desconhecido', {'juros': 'banco'}),
    ('antecipar fora de 0/1', {'antecipar': 'sim'}),
    ('fere a parcela mínima', {'valor': '1000', 'parcelas': '12'}),
    ('13 parcelas', {'parcelas': '13'}),
  ]) {
    test('recusa: $name', () {
      expect(SimulationQuery.decode({...valid, ...change}), isNull);
    });
  }

  test('recusa query vazia', () {
    expect(SimulationQuery.decode({}), isNull);
  });
}
