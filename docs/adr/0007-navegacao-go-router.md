# 0007 — Navegação com `go_router` e resultado como deep link

**Status:** aceita

## Contexto

O app tem três abas (Simular, Histórico, Taxas) e uma tela de resultado aberta a partir do simulador. Cada aba deve manter a própria pilha e a posição ao trocar de aba. A tela de resultado precisa de uma simulação inteira como entrada.

## Decisão

**`go_router`** com `StatefulShellRoute.indexedStack`:

| Rota | Tela |
|---|---|
| `/simular` | formulário com resumo ao vivo |
| `/simular/resultado?valor=150000&parcelas=10&juros=comprador&antecipar=0` | resumo, cronograma e comparação 1x–12x |
| `/historico` | últimas simulações |
| `/taxas` | tabela de taxas |

- O resultado é **descrito pela URL**. `SimulationQuery` converte a entrada em query string e de volta; parâmetro ausente, malformado ou que fere as regras de entrada vira `null`, e a página mostra "Este link não descreve uma simulação válida" com um botão para voltar.
- A página recalcula a simulação com a tabela de taxas atual. Não há objeto passado por `extra`, então a rota funciona igual vinda do botão, de um deep link ou de uma restauração de estado.
- Voltar do resultado leva sempre ao simulador (`context.go`), mesmo quando a tela foi aberta direto pelo link.

## Alternativas consideradas

- **Rotas nomeadas do `Navigator`** (`onGenerateRoute` com argumentos): bastaria para empilhar telas, mas abas com pilhas independentes exigiriam um `Navigator` por aba montado à mão, e argumentos em objeto não sobrevivem a deep link.
- **`extra` do `go_router` com o resultado pronto**: evita recalcular, mas `extra` não vai na URL e se perde na restauração; recalcular custa microssegundos.
- **auto_route**: tipagem forte, porém com geração de código. Para quatro rotas, o ganho não paga o `build_runner`.

## Consequências

- A query string é validada pelas mesmas regras do domínio (`SimulationInput.validate`), testada com casos inválidos um a um.
- Os testes de widget navegam pelo router real (`GoRouter.of(context).go(...)`), como faria um deep link.
- Deep link externo (App Links no Android, domínios associados no iOS) ainda não está configurado nas plataformas; a estrutura de rotas já está pronta para isso.
