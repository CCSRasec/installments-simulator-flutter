# ADRs — registros de decisão

Cada ADR registra uma decisão: o contexto, o que foi escolhido, as alternativas descartadas e o preço pago por ela.

| # | Decisão |
|---|---|
| [0001](0001-camadas-por-feature.md) | Camadas por feature, com o Cubit no papel de ViewModel |
| [0002](0002-bloc-cubit.md) | Gerência de estado com Cubit (`flutter_bloc`) |
| [0003](0003-dinheiro-e-tabela-price.md) | Dinheiro em centavos e Tabela Price exata em `BigInt` |
| [0004](0004-modelo-de-taxas.md) | Modelo de taxas: MDR por faixa, juros repassados e antecipação pró-rata |
| [0005](0005-datas-e-cronograma.md) | Datas sem hora em UTC, relógio injetado e cronograma D+30 |
| [0006](0006-persistencia-local.md) | Persistência local com `shared_preferences` e JSON versionado |
| [0007](0007-navegacao-go-router.md) | Navegação com `go_router` e resultado como deep link |
| [0008](0008-platform-channel-compartilhar.md) | Platform channel Kotlin/Swift para compartilhar a simulação |
| [0009](0009-flavors.md) | Flavors dev/prod: `productFlavors` no Android, `dart-define` no iOS |
| [0010](0010-estrategia-de-testes.md) | Estratégia de testes e pipeline |
