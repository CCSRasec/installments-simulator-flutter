# 0004 — Modelo de taxas: MDR por faixa, juros repassados e antecipação pró-rata

**Status:** aceita

## Contexto

O lojista quer responder três perguntas antes de passar o cartão: quanto fica cada parcela, quanto o comprador paga no total e quanto entra na conta dele, e quando. A resposta depende de quem assume o custo do parcelamento e se ele antecipa os recebíveis.

## Decisão

**Tabela de taxas** (`FeeTable`), editável e salva no aparelho. Os valores padrão são exemplos genéricos, sem relação com nenhuma adquirente:

| Campo | Padrão | Faixa aceita |
|---|---|---|
| MDR crédito à vista (1x) | 2,99% | 0–20% |
| MDR parcelado 2x a 6x | 3,49% | 0–20% |
| MDR parcelado 7x a 12x | 3,99% | 0–20% |
| Antecipação | 1,99% a.m. | 0–8% a.m. |
| Juros ao comprador | 2,99% a.m. | 0–15% a.m. |
| Receber só em dia útil | não | — |

**Quem assume os juros** (`InterestPayer`):

- **Lojista** ("sem juros"): o comprador paga o preço à vista dividido; o lojista absorve o MDR da faixa parcelada.
- **Comprador** ("com juros"): o preço é corrigido pela Tabela Price com a taxa de juros da tabela ([ADR 0003](0003-dinheiro-e-tabela-price.md)) e o comprador paga a diferença. O MDR incide sobre o total cobrado, porque é esse o valor que passa na maquininha.
- **1x é venda à vista**: sem prazo, não há juros a repassar, mesmo com "comprador paga" selecionado.

**Antecipação**: todas as parcelas entram em D+1 (ajustado para dia útil se a opção estiver ligada). O desconto de cada parcela é **juro simples pró-rata por dia** sobre o líquido dela, num mês comercial de 30 dias:

```
desconto = líquido × taxa mensal × dias até o vencimento original / 30
```

O desconto é limitado ao líquido da parcela: nenhuma taxa leva o recebível a negativo.

**Limites de entrada**: venda de R$ 1,00 a R$ 1.000.000,00, de 1 a 12 parcelas, parcela mínima de R$ 5,00 calculada sobre o preço à vista (assim a lista de parcelas disponíveis não muda quando a taxa muda). Baixar o valor reduz as parcelas escolhidas ao máximo permitido.

O resultado mostra também o **custo sobre o à vista**: `(preço à vista − líquido) / preço à vista`. Quando os juros cobrados do comprador passam do custo do lojista, a linha vira "ganho sobre o à vista".

## Alternativas consideradas

- **Parcelado emissor** (o banco do comprador financia e o lojista recebe à vista): é outra modalidade, em que o lojista não decide a taxa de juros. Ficou fora do escopo para o simulador ter uma única fórmula de juros.
- **Desconto composto na antecipação**: matematicamente mais "correto", mas o mercado cobra antecipação como taxa mensal simples pró-rata, e é isso que o lojista compara.
- **Taxa de juros calculada para o lojista receber exatamente o à vista**: interessante como evolução ("repassar todas as taxas"), mas inverte a fórmula (busca numérica da taxa) e complica a explicação na tela.
- **MDR aplicado por parcela, com arredondamento em cada uma**: a soma do MDR por parcela poderia diferir do MDR do total por alguns centavos.

## Consequências

- O lojista vê o efeito de cada decisão na hora (o resumo recalcula a cada tecla) e compara 1x a 12x lado a lado.
- O modelo é uma simplificação honesta: não inclui taxa fixa por transação, aluguel de maquininha nem IOF sobre a antecipação. Está nas limitações do README.
