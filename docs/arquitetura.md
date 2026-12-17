# Arquitetura

## Camadas

```mermaid
flowchart TB
  subgraph app[app/]
    Deps[AppDependencies<br/>composition root]
    Router[go_router<br/>StatefulShellRoute]
    Flavor[AppFlavor]
  end
  subgraph presentation[features/*/presentation]
    Pages[Pages e widgets]
    Cubits[SimulatorCubit · FeeTableCubit · HistoryCubit]
  end
  subgraph domain[features/*/domain + core/money + core/time]
    Simulator
    Price[priceTableTotal]
    Calendar[SettlementCalendar]
    Types[Money · BasisPoints · CalendarDate]
    Contracts[[FeeTableRepository<br/>HistoryRepository]]
  end
  subgraph data[features/*/data + core/storage]
    Repos[LocalFeeTableRepository<br/>LocalHistoryRepository]
    Store[(KeyValueStore<br/>shared_preferences)]
  end
  subgraph native[Android / iOS]
    Kotlin[MainActivity.kt<br/>Intent.ACTION_SEND]
    Swift[AppDelegate.swift<br/>UIActivityViewController]
  end

  Pages --> Cubits
  Cubits --> Simulator
  Cubits --> Contracts
  Simulator --> Price
  Simulator --> Calendar
  Repos -. implementa .-> Contracts
  Repos --> Store
  Pages -->|MethodChannel share| Kotlin
  Pages -->|MethodChannel share| Swift
  Deps --> Repos
  Deps --> Cubits
```

Regras de dependência:

- `domain` não importa Flutter, `intl` nem pacote de persistência.
- `data` conhece o domínio e o `KeyValueStore`; não conhece telas.
- `presentation` fala com o domínio e com os cubits; a formatação pt-BR fica em `core/format`.
- Só `AppDependencies` cria implementações concretas.

## Fluxo principal: simular

```mermaid
sequenceDiagram
  actor L as Lojista
  participant P as SimulatorPage
  participant C as SimulatorCubit
  participant S as Simulator
  participant H as HistoryCubit
  participant R as go_router
  participant RP as ResultPage

  L->>P: digita "150000"
  P->>C: amountChanged(Money(150000))
  C->>S: simulate(input, fees, saleDate)
  S-->>C: Simulated(result)
  C-->>P: SimulatorState (resumo ao vivo)
  L->>P: escolhe 10x e "Comprador paga"
  P->>C: installmentsChanged / payerChanged
  L->>P: "Ver cronograma e comparação"
  P->>H: record(result)
  P->>R: go(/simular/resultado?valor=150000&parcelas=10&juros=comprador&antecipar=0)
  R->>RP: SimulationQuery.decode(query)
  RP->>S: simulate + compareAll(1x..12x)
  RP-->>L: resumo, cronograma, gráfico e tabela
```

## Como a conta é feita

```mermaid
flowchart LR
  In[SimulationInput] --> V{validate}
  V -- erro --> Rej[Rejected]
  V -- ok --> T{pagador}
  T -- lojista ou 1x --> Total[total = preço à vista]
  T -- comprador e n>1 --> PriceT[total = round n·PMT<br/>Tabela Price em BigInt]
  Total --> Split
  PriceT --> Split[parcelas = total.split n<br/>sobra na 1ª]
  Split --> MDR[MDR = round total·faixa<br/>split n, sobra na 1ª]
  MDR --> Due[vencimento k = venda + 30·k<br/>ajuste de dia útil opcional]
  Due --> A{antecipar?}
  A -- não --> Res[Receivable: recebe no vencimento]
  A -- sim --> Disc[recebe em D+1<br/>desconto = líquido·taxa·dias/30<br/>limitado ao líquido]
  Disc --> Res
  Res --> Out[Simulated SimulationResult]
```

Detalhes e trade-offs: [ADR 0003](adr/0003-dinheiro-e-tabela-price.md), [ADR 0004](adr/0004-modelo-de-taxas.md) e [ADR 0005](adr/0005-datas-e-cronograma.md).

## Estado e navegação

- Os três cubits são criados acima do router, então o formulário e o histórico sobrevivem à troca de aba ([ADR 0002](adr/0002-bloc-cubit.md)).
- Um `BlocListener` na raiz repassa cada `FeeTableReady` para `SimulatorCubit.feesChanged`.
- A tela de resultado é reconstruída a partir da URL ([ADR 0007](adr/0007-navegacao-go-router.md)).

## Recursos de Dart 3 usados

| Recurso | Onde |
|---|---|
| `extension type` | `Money`, `BasisPoints`, `CalendarDate` |
| `sealed class` + `switch` exaustivo | `SimulationOutcome`, `InputError`, estados dos cubits |
| Patterns em JSON | `LocalFeeTableRepository.decode`, `LocalHistoryRepository` |
| Guardas em `switch` (`when`) | pagador × número de parcelas no `Simulator` |
| Records e desestruturação | `for (final (index, outcome) in outcomes.indexed)`, `final [first, second] = ...` nos testes |
| Elementos nulos em coleções (`?valor`) | argumentos do canal nativo, histórico |
