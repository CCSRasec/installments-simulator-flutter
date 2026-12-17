# 0003 — Dinheiro em centavos e Tabela Price exata em `BigInt`

**Status:** aceita

## Contexto

A Tabela Price usa potência e divisão: `PMT = PV · i / (1 − (1 + i)^−n)`. Com `double`, `1.0299^12` já carrega erro de representação, e o erro vira centavo errado no total, que o lojista confere contra o extrato da maquininha. Além disso, dividir um total em parcelas inteiras quase nunca fecha: sobram centavos que precisam ir para algum lugar.

## Decisão

1. **`Money` é um `extension type` sobre `int` (centavos).** Em tempo de execução é um `int` sem custo de objeto; em compilação não se mistura com quantidade de parcelas ou dias. Taxas são `BasisPoints` (1 bp = 0,01%), também `extension type` sobre `int`.
2. **A Tabela Price é calculada como razão de inteiros.** Com `i = r / 10000`:

   ```
   total = n · PV · r · (10000 + r)^n / (10000 · ((10000 + r)^n − 10000^n))
   ```

   Numerador e denominador são `BigInt` (`(10000 + r)^12` passa de 10^48), a divisão é feita **uma única vez**, no fim.
3. **Arredondamento meio para cima** (`divideRoundHalfUp`): o "arredondamento comercial", que é o que o lojista espera ver. Todo valor que passa por ele é não negativo (preço, taxa, desconto), então não há ambiguidade de sinal.
4. **Arredonda-se o total, não a parcela.** O comprador paga `round(n · PMT)`. Arredondar a parcela e multiplicar por `n` acumularia até `n/2` centavos de erro.
5. **A sobra dos centavos vai para a primeira parcela.** `Money.split(n)` dá `total ~/ n` a cada parcela e soma o resto à primeira. Ex.: R$ 1.000,00 em 12x = 1 × R$ 83,37 + 11 × R$ 83,33. A tela mostra exatamente isso ("1x de R$ 83,37 + 11x de R$ 83,33").
6. **O MDR é calculado sobre o total e dividido pela mesma regra.** O resto do MDR também cai na primeira parcela, então a soma por parcela bate exatamente com o MDR total.
7. `double` só aparece na formatação (`NumberFormat` recebe `num`), nunca num valor que volta para a conta.

## Alternativas consideradas

- **`double` com arredondamento no fim**: o erro da potência já aparece antes do arredondamento em alguns casos de borda; não dá para garantir o centavo.
- **Pacote `decimal`/`rational`**: resolveria, mas a fórmula fechada em inteiros é curta e não traz dependência. O teste confere contra frações exatas calculadas fora do app.
- **Meio-para-par (banker's rounding)**: neutro em somas grandes, mas estranho para lojista ("por que 0,5 centavo desceu?"). Como cada simulação arredonda poucas vezes, o viés não pesa.
- **Sobra na última parcela**: também é usado no mercado. Escolhi a primeira porque a primeira cobrança é a que o comprador confere ao passar o cartão, e o valor total fica visível desde o início.
- **Distribuir 1 centavo nas primeiras parcelas**: parcelas ficariam com até três valores diferentes na tela.

## Consequências

- Invariantes testadas para 1x a 12x, os dois pagadores e com/sem antecipação: soma das parcelas = total do comprador; líquido = total − MDR − antecipação.
- Valor máximo de R$ 1.000.000,00 a 15% a.m. em 12x roda sem estouro.
- Casos de borda com esperado calculado fora do app: 1 parcela, 12 parcelas, taxa zero, meio centavo exato (5.000,5 → 5.001) e valor mínimo.
