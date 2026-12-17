# 0002 — Gerência de estado com Cubit (`flutter_bloc`)

**Status:** aceita

## Contexto

Três pedaços de estado vivem acima das telas: o formulário do simulador, a tabela de taxas e o histórico. Todos mudam por intenção explícita do usuário (digitar, salvar, limpar) e precisam de estados de carregamento e falha nos que tocam disco.

## Decisão

**Cubit** (`flutter_bloc` 9) para os três, com estado imutável:

- `FeeTableCubit` e `HistoryCubit` expõem `sealed class` (`FeeTableLoading | FeeTableReady`, `HistoryLoading | HistoryLoaded | HistoryFailure`). A View faz `switch` exaustivo; estado novo sem tratamento vira erro de compilação.
- `SimulatorCubit` tem um único estado (`SimulatorState`) com a entrada, a tabela em uso e o `SimulationOutcome` (`Simulated | Rejected`, também `sealed`). A conta é síncrona: cada intenção emite o estado já recalculado, sem debounce e sem "carregando".
- Estados estendem `Equatable`, o que deixa o `bloc_test` comparar sequências de estados por valor.
- Os cubits ficam **acima do router** (`MultiBlocProvider` no `InstallmentsApp`). O formulário sobrevive à troca de aba e à ida e volta do resultado.
- A tabela de taxas chega ao simulador por um `BlocListener` na raiz, que chama `SimulatorCubit.feesChanged`. Os cubits não se conhecem.

## Alternativas consideradas

- **Bloc com eventos**: rastreabilidade maior (cada evento é uma classe, dá para usar transformers como `debounce` e `droppable`). Aqui nenhum fluxo precisa de concorrência entre eventos, e os métodos do Cubit são mais diretos de ler. Se aparecer uma busca remota com debounce, aquele ponto vira Bloc.
- **Provider + ChangeNotifier**: menos dependência, mas `notifyListeners` não carrega o estado anterior e o novo, e os testes de sequência ficam manuais.
- **Riverpod**: ótimo para derivar estado e dispensa `BuildContext`, mas mistura DI e estado num conceito novo; o objetivo deste projeto é mostrar o padrão Bloc, muito usado em apps de pagamento.
- **Cubits que se escutam** (`SimulatorCubit` assinando o stream do `FeeTableCubit`): acoplaria os dois e exigiria cancelar assinatura no `close`. O `BlocListener` resolve a ligação na camada de apresentação.

## Consequências

- `bloc_test` cobre cada transição, inclusive falhas de disco (repositórios fake que lançam erro).
- Falha ao ler as taxas não trava o app: o cubit emite a tabela padrão. Falha ao gravar mantém a tabela anterior e sinaliza `FeeSaveStatus.failed`, que a tela mostra num snackbar.
- `SimulatorCubit` recebe `Clock` por construtor; a data da venda é sempre a do relógio injetado.
