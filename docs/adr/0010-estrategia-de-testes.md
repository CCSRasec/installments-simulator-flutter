# 0010 — Estratégia de testes e pipeline

**Status:** aceita

## Contexto

O valor do app está na conta. Um centavo errado no total do comprador ou um dia errado no cronograma é bug de produção, mesmo que a tela esteja bonita. Cobertura de linha não garante que um teste falharia se a regra estivesse errada.

## Decisão

- **Pirâmide** com a base no domínio: `Simulator`, Tabela Price, `Money.split`, arredondamento, calendário e validação de entrada, com esperados calculados fora do app (frações exatas).
- **Invariantes** em laço (1x a 12x × pagador × antecipação): soma das parcelas fecha com o total e o líquido fecha com total − MDR − antecipação.
- **`bloc_test`** em cada Cubit, inclusive caminhos de falha de disco com repositórios fake.
- **Repositórios** com `KeyValueStore` em memória e conteúdo corrompido de propósito.
- **Widget tests** por estado de cada tela (vazio, erro, carregando, sucesso), navegação pelo router real, fonte 2×, temas claro e escuro, contraste (`textContrastGuideline`) e área de toque.
- **Um fluxo principal compartilhado** (`test/helpers/main_flow.dart`): roda como teste de widget headless em todo `flutter test` e como `integration_test` em aparelho. O mesmo roteiro, dois ambientes.
- **Mutação manual** nas regras de negócio (ver [docs/testes.md](../testes.md)).
- **Cobertura mínima de 90% em domínio + cubits**, conferida por `tool/coverage_report.dart`, que também resume dados e apresentação.
- **Pipeline**: `scripts/ci.sh` (formatação, `flutter analyze --fatal-infos`, testes, cobertura, APK dev debug). O GitHub Actions roda o mesmo script em `ubuntu-latest`, sem lógica própria.

## Alternativas consideradas

- **Golden tests**: pegariam regressão visual do gráfico, mas quebram por diferença de fonte entre macOS e Linux sem um setup de fontes dedicado. Ficaram como evolução.
- **Ferramenta de mutação automática**: não há uma madura para Dart/Flutter hoje; a mutação manual, registrada, cobre os pontos que importam.
- **`mocktail` para os repositórios**: fakes escritos à mão são poucos, legíveis e simulam falha com um booleano.
- **Limiar de cobertura no total**: puniria widget de layout e incentivaria teste que só renderiza. O limiar fica onde está a regra.

## Consequências

- O teste de integração precisa de emulador ou aparelho e não roda no CI. O mesmo roteiro roda headless em todo `flutter test`.
- O código nativo (Kotlin/Swift) é validado por compilação, não por teste automatizado.
