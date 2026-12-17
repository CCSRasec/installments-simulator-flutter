# 0001 — Camadas por feature, com o Cubit no papel de ViewModel

**Status:** aceita

## Contexto

O app é pequeno (quatro telas), mas a regra de negócio não é: Tabela Price, MDR por faixa, antecipação pró-rata e cronograma com datas. Essa conta precisa ser testada sem widget, sem plataforma e sem relógio real. Ao mesmo tempo, o código deve mostrar uma organização que aguente crescer.

## Decisão

Pastas por **feature** e, dentro de cada uma, as camadas de sempre:

```
lib/
  app/        composition root, router, tema, flavor
  core/       Money, BasisPoints, arredondamento, CalendarDate, Clock,
              formatação pt-BR, KeyValueStore, canal nativo
  features/
    simulation/  domain (Simulator, Tabela Price, calendário de liquidação)
                 presentation (SimulatorCubit, páginas, gráfico)
    fees/        domain (FeeTable) · data (repositório local) · presentation
    history/     domain (HistoryEntry) · data · presentation
```

- **domain** é Dart puro: não importa Flutter, `shared_preferences` nem `intl`. `Simulator` é uma função pura de (entrada, taxas, data da venda) para resultado.
- **data** implementa os contratos do domínio (`FeeTableRepository`, `HistoryRepository`) sobre um `KeyValueStore`.
- **presentation** segue um MVVM enxuto: a página é a View, o **Cubit é o ViewModel** (estado imutável, métodos de intenção) e não há regra de negócio no widget.
- A injeção é por construtor. `AppDependencies` é o único lugar que conhece as implementações concretas; os testes montam o app com fakes no lugar delas.

```mermaid
flowchart LR
  subgraph presentation
    Page -->|intenção| Cubit
    Cubit -->|estado imutável| Page
  end
  subgraph domain
    Simulator
    Contracts[[FeeTableRepository / HistoryRepository]]
  end
  subgraph data
    Local[Local*Repository] --> Store[(KeyValueStore)]
  end
  Cubit --> Simulator
  Cubit --> Contracts
  Local -. implementa .-> Contracts
```

## Alternativas consideradas

- **Camadas globais** (`lib/domain`, `lib/data`, `lib/presentation`): funcionam em app pequeno, mas espalham uma feature por três pastas e incentivam dependência cruzada.
- **Pacotes por feature (workspace do Dart/melos)**: isolamento forte e build incremental. Para três features é cerimônia demais; é o próximo passo se o app crescer (ver README).
- **Clean Architecture com casos de uso por classe** (`SimulateInstallments`, `SaveFeeTable`...): aqui cada caso de uso seria uma linha repassando para o `Simulator` ou para o repositório. O `Simulator` já é o caso de uso.

## Consequências

- O domínio tem a maior parte dos testes e roda em milissegundos.
- `simulation` depende de `fees/domain` (precisa da `FeeTable`). A dependência é só de domínio para domínio, na direção certa.
- O resultado da simulação não fica em memória entre telas: a página de resultado recalcula a partir da URL ([ADR 0007](0007-navegacao-go-router.md)). Como a conta é pura e barata, isso sai de graça.
