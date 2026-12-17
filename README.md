# Simulador de Parcelamento — Flutter

[![CI](https://github.com/CCSRasec/installments-simulator-flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/CCSRasec/installments-simulator-flutter/actions/workflows/ci.yml)

App para o lojista que vende no cartão decidir como parcelar antes de passar a venda. Ele informa o valor, escolhe quem assume os juros (lojista ou comprador), o número de parcelas e se vai antecipar os recebíveis. O app mostra o valor de cada parcela, o total pago pelo comprador, quanto o lojista recebe líquido e quando, e compara de 1x a 12x em gráfico e tabela. A tabela de taxas (MDR por faixa, antecipação e juros) é editável e fica salva no aparelho, junto com o histórico das últimas simulações. A proposta pode ser enviada ao comprador pela folha de compartilhamento nativa.

Competências que o projeto comprova: Flutter/Dart 3 (`extension type`, `sealed class`, pattern matching), Bloc/Cubit, MVVM por feature, cálculo financeiro exato (Tabela Price em inteiros, arredondamento documentado), platform channels em Kotlin e Swift, flavors, `go_router`, `intl` pt-BR, acessibilidade, testes unitários/de widget/de integração com mutação manual, FVM e CI.

## Pré-requisitos

| Ferramenta | Versão |
|---|---|
| Flutter | **3.50.1** (stable), fixado em `.fvmrc` |
| Dart | 3.14 |
| FVM | recomendado (`fvm install` lê o `.fvmrc`) |
| Android | SDK com a API mínima do Flutter 3.50; JDK 21 para o Gradle |
| iOS | Xcode compatível com Flutter 3.50; iOS 15+ |

Sem FVM, troque `fvm flutter` por `flutter` nos comandos (com a mesma versão).

Não há chave, token nem arquivo de configuração para preencher: o app não fala com nenhum servidor.

## Como rodar

```bash
fvm flutter pub get
```

Android, com flavor (`dev` instala "Parcelas Dev" ao lado do "Parcelas"):

```bash
fvm flutter run --flavor dev
fvm flutter run --flavor prod
```

iOS (sem schemes por flavor; o flavor vem do `dart-define`, padrão `dev`):

```bash
fvm flutter run --dart-define=APP_FLAVOR=prod
```

## Telas

| Aba / rota | O que faz |
|---|---|
| **Simular** (`/simular`) | Valor com máscara de centavos, quem assume os juros, parcelas (só as que respeitam a parcela mínima), antecipação. O resumo recalcula a cada tecla. |
| **Resultado** (`/simular/resultado?...`) | Resumo, cronograma por parcela (bruto, MDR, antecipação, líquido, datas) e aba "Comparar 1x–12x" com gráfico de barras e tabela. Botão de compartilhar com o comprador. A URL descreve a simulação inteira. |
| **Histórico** (`/historico`) | Últimas 20 simulações; tocar numa restaura o formulário. |
| **Taxas** (`/taxas`) | MDR por faixa, antecipação, juros ao comprador e "receber só em dia útil". Validação de faixa por campo. |

## Testes e cobertura

```bash
fvm flutter test --coverage
fvm dart run tool/coverage_report.dart 90
```

O segundo comando grava `coverage/summary.md` com a cobertura por camada e falha se domínio + cubits ficarem abaixo de 90%.

Teste de integração (precisa de emulador ou aparelho; não roda no CI):

```bash
fvm flutter test integration_test/app_flow_test.dart --flavor dev
```

### Resultado atual

- **159 testes** (130 unitários e 29 de widget) passando.
- Cobertura: domínio **97,1%**, cubits **97,4%**, domínio + cubits **97,2%**, dados **100%**, apresentação **97,7%**, total **97,1%**.
- **21 mutações manuais** nas regras de negócio, todas mortas pelos testes.
- O roteiro do teste de integração também roda headless em todo `flutter test`. Detalhes em [docs/testes.md](docs/testes.md).

## CI

A pipeline é um script só, que roda igual na máquina e no GitHub Actions:

```bash
scripts/ci.sh             # formatação, analyze, testes, cobertura e APK dev debug
scripts/ci.sh --skip-build
```

| Etapa | Comando |
|---|---|
| Formatação | `dart format --set-exit-if-changed` |
| Análise | `flutter analyze --fatal-infos --fatal-warnings` |
| Testes | `flutter test --coverage` |
| Cobertura | `tool/coverage_report.dart` (domínio + cubits ≥ 90%, ajustável por `COVERAGE_MIN`) |
| Build | `flutter build apk --flavor dev --debug` (não precisa de aparelho) |

O script usa `fvm` quando existe e cai para `flutter` quando não existe. O workflow [.github/workflows/ci.yml](.github/workflows/ci.yml) roda o mesmo `scripts/ci.sh` em `ubuntu-latest`, em push na `main` e em pull requests, com Java 21 (Temurin), a versão do Flutter lida do `.fvmrc`, `permissions: contents: read` e cancelamento de execuções antigas. A cobertura e o APK ficam como artefatos da execução, e o resumo da cobertura aparece na página do job. Em repositório público, os runners padrão do GitHub não têm custo.

## Arquitetura

Camadas por feature, com o Cubit no papel de ViewModel e o domínio em Dart puro. Diagramas e fluxo principal em [docs/arquitetura.md](docs/arquitetura.md).

```
lib/
  app/        composition root, router (go_router), tema claro/escuro, flavor
  core/       Money, BasisPoints, arredondamento, CalendarDate, Clock,
              formatação pt-BR, máscara de valor, KeyValueStore, canal nativo
  features/
    simulation/  domain (Simulator, Tabela Price, calendário de liquidação)
                 presentation (SimulatorCubit, simulador, resultado, gráfico)
    fees/        domain (FeeTable) · data (repositório local) · presentation
    history/     domain (HistoryEntry) · data · presentation
android/  MainActivity.kt: canal de compartilhamento; productFlavors dev/prod
ios/      AppDelegate.swift: canal de compartilhamento (UIActivityViewController)
```

## Decisões (ADRs)

| Tema | Resumo | ADR |
|---|---|---|
| Camadas | Pastas por feature, domínio puro, Cubit como ViewModel, DI por construtor | [0001](docs/adr/0001-camadas-por-feature.md) |
| Estado | Cubit com estados `sealed` e `Equatable`; por que não Bloc com eventos, Provider ou Riverpod | [0002](docs/adr/0002-bloc-cubit.md) |
| Dinheiro | Centavos em `extension type`; Tabela Price exata em `BigInt`; meio para cima; sobra na 1ª parcela | [0003](docs/adr/0003-dinheiro-e-tabela-price.md) |
| Taxas | MDR por faixa, juros repassados ao comprador, 1x sem juros, antecipação simples pró-rata | [0004](docs/adr/0004-modelo-de-taxas.md) |
| Datas | Dia sem hora em UTC, relógio injetado, D+30 por parcela, dias úteis sem feriados | [0005](docs/adr/0005-datas-e-cronograma.md) |
| Persistência | `shared_preferences` com JSON versionado e leitura tolerante | [0006](docs/adr/0006-persistencia-local.md) |
| Navegação | `go_router` com abas e resultado como deep link | [0007](docs/adr/0007-navegacao-go-router.md) |
| Nativo | `MethodChannel` Kotlin/Swift para compartilhar, com cópia como plano B | [0008](docs/adr/0008-platform-channel-compartilhar.md) |
| Flavors | `productFlavors` no Android, `dart-define` no iOS | [0009](docs/adr/0009-flavors.md) |
| Testes | Pirâmide, fluxo compartilhado widget/integração, mutação manual, pipeline | [0010](docs/adr/0010-estrategia-de-testes.md) |

## Segurança e privacidade

- **Sem rede**: o app não faz nenhuma requisição. Nada sai do aparelho, exceto o texto que o próprio lojista escolhe compartilhar.
- **Sem dado sensível**: não há dado de cartão, do comprador nem do lojista. Só taxas e totais de simulação.
- **O texto compartilhado não expõe as taxas do lojista**: leva parcelas, total e juros; o MDR e o líquido ficam de fora (testado).
- **Entrada validada nas fronteiras**: campo de valor só aceita dígitos e tem limite; percentuais aceitam até duas casas e respeitam teto por campo; a query string do resultado passa pelas mesmas regras do domínio; JSON lido do disco é conferido por pattern matching e descartado se inválido.
- **Backup**: `android:allowBackup="false"`.
- **Sem segredos no repositório**: não há chave nem token; o APK de release é assinado com a chave de debug porque o app não vai para loja.

## Limitações conhecidas

- **Feriados não entram** no ajuste de dia útil: só sábado e domingo ([ADR 0005](docs/adr/0005-datas-e-cronograma.md)).
- O modelo não inclui taxa fixa por transação, aluguel de maquininha, IOF sobre a antecipação nem a modalidade "parcelado emissor" ([ADR 0004](docs/adr/0004-modelo-de-taxas.md)).
- As taxas padrão são exemplos genéricos, não de uma adquirente real.
- Sem schemes por flavor no iOS: os dois flavors dividem o bundle e separam os dados pelo prefixo das chaves.
- O teste de integração não foi executado neste ambiente (precisa de aparelho); o mesmo roteiro roda headless.
- Textos só em pt-BR, sem arquivos ARB; moeda e datas pelo `intl`.
- Deep link externo (App Links no Android, domínios associados no iOS) não está configurado nas plataformas.

## Evolução para produção

1. Tabela de taxas vinda do backend da adquirente, por contrato do lojista, com o arquivo local como cache.
2. Calendário de liquidação com feriados fornecido pelo servidor.
3. Opção "repassar todas as taxas": calcular a taxa de juros que faz o lojista receber exatamente o preço à vista.
4. Golden tests do gráfico com fontes fixadas no CI; teste de integração num emulador no CI.
5. Internacionalização com ARB e schemes por flavor no iOS.
6. Pacotes por feature (workspace do Dart) quando o app passar de três features.

## Uso de IA

Usei o Claude Code (Anthropic) como assistente para acelerar a escrita de código, testes e documentação. O escopo do produto, as decisões registradas nos ADRs (modelo de taxas, regra de arredondamento, onde cai a sobra dos centavos, o que vai no texto ao comprador) e a revisão final ficaram comigo.

Como validei o que foi gerado: esperados financeiros conferidos com frações exatas fora do app, invariantes em laço para 1x a 12x, mutação manual registrada em [docs/testes.md](docs/testes.md), lint estrito sem nenhum aviso e build real do APK e do app para o simulador iOS.

## Contribuições

Este repositório é um portfólio pessoal: não aceito pull requests externos (eles são fechados automaticamente). Leitura, fork e estudo são bem-vindos. Veja [CONTRIBUTING.md](CONTRIBUTING.md) e, para relatar uma vulnerabilidade, [SECURITY.md](SECURITY.md).

## Licença

[MIT](LICENSE) © 2026 Chrystian Cesar dos Santos
