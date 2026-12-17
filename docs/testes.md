# Estratégia de testes

Decisão e alternativas em [ADR 0010](adr/0010-estrategia-de-testes.md).

## Pirâmide

| Nível | Onde | O que cobre |
|---|---|---|
| Unitário — domínio | `test/features/simulation/domain`, `test/features/fees/fee_table_test.dart`, `test/core/money_test.dart`, `test/core/calendar_date_test.dart` | Tabela Price, `Simulator` (lojista/comprador, faixas de MDR, antecipação, dias úteis), `Money.split`, arredondamento, `BasisPoints`, validação de entrada, calendário |
| Unitário — dados | `test/features/fees/local_fee_table_repository_test.dart`, `test/features/history/local_history_repository_test.dart`, `test/core/key_value_store_test.dart` | ida e volta do JSON, conteúdo corrompido, faixa inválida, limite de 20 itens, item estragado pulado, prefixo por flavor |
| Unitário — cubits | `test/features/*/…_cubit_test.dart` | sequência de estados com `bloc_test`, falhas de leitura e escrita, recálculo ao trocar taxas, restauração do histórico |
| Unitário — apresentação e app | `simulation_query_test`, `simulation_texts_test`, `format_test`, `native_share_test`, `flavor_test` | query string do deep link, textos (inclusive o que vai ao comprador), formatação pt-BR, campo de valor, canal nativo com mock, resolução do flavor |
| Widget | `test/widget/` | estados de cada tela, navegação pelo router real, compartilhar com e sem folha nativa, confirmação ao limpar, validação das taxas, fonte 2×, temas claro/escuro, contraste e área de toque, descrição do gráfico para leitor de tela |
| Fluxo principal | `test/helpers/main_flow.dart` | simular → cronograma → comparação → voltar → histórico → restaurar. Roda headless em `test/widget/app_flow_test.dart` e em aparelho em `integration_test/app_flow_test.dart` |

Relógio fixo (quinta-feira, 15/01/2026, 13:00 UTC) em todos os testes que dependem de data.

## Casos de borda financeiros

- 1 parcela e 12 parcelas, nos dois pagadores;
- valor mínimo (R$ 1,00), valor máximo (R$ 1.000.000,00 a 15% a.m. em 12x, sem estouro);
- parcela mínima no limite exato (R$ 60,00 em 12x passa, R$ 59,99 não);
- taxa de juros zero e taxa de antecipação zero;
- meio centavo exato (5.000,5 → 5.001) e logo abaixo do meio (1.045,07 → 1.045);
- sobra de centavos na primeira parcela e no primeiro MDR (R$ 1.000,00 em 12x);
- 1x com "comprador paga" não cobra juros;
- desconto de antecipação nunca passa do líquido da parcela;
- vencimento no sábado e antecipação numa sexta com dias úteis ligados.

Os esperados da Tabela Price e da antecipação foram calculados fora do app com frações exatas (`fractions` do Python) e estão comentados nos testes.

## Mutação manual

Cobertura diz que a linha rodou, não que o teste falharia se a regra estivesse errada. Para cada ponto abaixo, apliquei a quebra no código, rodei só os testes daquela área e desfiz a quebra (conferido com `diff` contra uma cópia do `lib/`).

| Ponto | Mutação | Resultado |
|---|---|---|
| `divideRoundHalfUp` | `>=` → `>` (meio centavo desce) | morta (2 testes) |
| `Money.split` | sobra vai para a última parcela | morta (4) |
| `priceTableTotal` | esquece o fator `n` no numerador | morta (7) |
| `Simulator` | juros também em 1x (`n > 1` → `n >= 1`) | morta (1) |
| `Simulator` | desconto de antecipação sem teto no líquido | morta (1) |
| `Simulator` | antecipação em D+0 em vez de D+1 | morta (2) |
| `Simulator` | MDR sobre o preço à vista em vez do total cobrado | morta (1) |
| `Simulator` | vencimento sem ajuste de dia útil | morta (2) |
| `MdrTier` | 7x na faixa "até 6x" (`<= 6` → `<= 7`) | morta (2) |
| `SimulationInput.validate` | parcela mínima com `<=` | morta (3) |
| `WeekdaysCalendar` | sábado vai para domingo | morta (3) |
| `SimulationResult.merchantCostBasisPoints` | trunca em vez de arredondar | morta (1) |
| `SimulatorCubit` | não reduz parcelas ao baixar o valor | morta (1) |
| `SimulatorCubit` | `feesChanged` ignora a tabela nova | morta (1) |
| `FeeTableCubit` | salva tabela fora da faixa | morta (1) |
| `LocalFeeTableRepository` | aceita taxa fora da faixa ao ler | morta (1) |
| `LocalHistoryRepository` | guarda um item além da capacidade | morta (1) |
| `LocalHistoryRepository` | grava no fim em vez do topo | morta (2) |
| `LocalHistoryRepository` | aceita data sem fuso | morta (1) |
| `SimulationQuery` | aceita entrada que fere as regras | morta (2) |
| `MethodChannelNativeShare` | `PlatformException` vira `true` | morta (1) |

Nenhum mutante sobreviveu.

## O que ficou sem teste automatizado

- **Código nativo (Kotlin/Swift)**: compila no APK e no build para o simulador iOS; abrir a folha de compartilhamento precisa de aparelho. O contrato do canal é testado do lado Dart.
- **`integration_test/`**: precisa de emulador ou aparelho e **não foi executado** neste ambiente. O mesmo roteiro roda headless em `test/widget/app_flow_test.dart` a cada `flutter test`.
- **Pixels do gráfico**: o `CustomPainter` é exercitado (sem exceção, com fonte 2×) e tem descrição semântica testada; golden tests ficaram como evolução.
- **`main.dart` e `AppDependencies.production`**: só montam as peças; rodam no build.

## Como rodar

```bash
fvm flutter test --coverage
fvm dart run tool/coverage_report.dart 90
```

Teste de integração (emulador ou aparelho conectado):

```bash
fvm flutter test integration_test/app_flow_test.dart --flavor dev
```

No iOS, sem o `--flavor` (`--dart-define=APP_FLAVOR=dev` é opcional).
