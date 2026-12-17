# 0009 — Flavors dev/prod: `productFlavors` no Android, `dart-define` no iOS

**Status:** aceita

## Contexto

É comum instalar a versão de desenvolvimento ao lado da de produção no mesmo aparelho, com nome diferente e dados separados. Este app não tem backend nem chaves, então o flavor muda pouca coisa, mas a estrutura precisa estar pronta.

## Decisão

- **Android**: `productFlavors` `dev` e `prod` na dimensão `env`. O `dev` tem `applicationIdSuffix = ".dev"`, `versionNameSuffix = "-dev"` e nome "Parcelas Dev"; o `prod` se chama "Parcelas". O nome vem de `resValue`, referenciado no manifesto.
- **iOS**: sem schemes por flavor. O flavor vem de `--dart-define=APP_FLAVOR=prod` (padrão `dev`).
- **Dart**: `AppFlavor.resolve` prefere o `appFlavor` do Flutter (preenchido pelo `--flavor` do Gradle) e cai para o `dart-define`. Valor desconhecido vira `dev`.
- O flavor define o título do app, uma faixa "DEV" no canto da tela e o **prefixo das chaves locais**, que separa os dados quando os dois flavors dividem o mesmo bundle no iOS.

## Alternativas consideradas

- **Schemes e configurations por flavor no Xcode**: separariam bundle ID e ícone no iOS também. Exigem editar o `project.pbxproj` em vários pontos e não trazem ganho enquanto não há serviço externo por ambiente.
- **`flutter_flavorizr`**: gera tudo, mas adiciona muito arquivo para dois flavors sem configuração própria.
- **Só `dart-define` nas duas plataformas**: no Android não daria `applicationId` diferente, e as duas versões não conviveriam no aparelho.

## Consequências

- No Android, `--flavor` é obrigatório: `fvm flutter run --flavor dev`.
- O APK do CI é o `dev` em debug, para provar que o build compila sem precisar de chave de assinatura.
- Quando houver backend, a URL e as chaves por ambiente entram no mesmo ponto (`AppFlavor`), vindas de `--dart-define-from-file` com um arquivo `.example` versionado.
