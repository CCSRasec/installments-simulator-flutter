# 0008 — Platform channel Kotlin/Swift para compartilhar a simulação

**Status:** aceita

## Contexto

Depois de simular, o lojista costuma mandar a proposta para o comprador por mensagem. O texto enviado deve ter só o que interessa ao comprador (parcelas, total, juros), nunca as taxas do lojista. O projeto também precisa mostrar integração nativa real nas duas plataformas.

## Decisão

`MethodChannel('dev.ccsrasec.installments/share')`, método `shareText` com `{text, subject?}`:

- **Android** (`MainActivity.kt`): `Intent.ACTION_SEND` com `text/plain` dentro de `Intent.createChooser`. Devolve `false` se não houver app para receber (`ActivityNotFoundException`) e `invalid_args` se o texto vier vazio.
- **iOS** (`AppDelegate.swift`): `UIActivityViewController` apresentado no view controller do topo da cena ativa. Um `UIActivityItemSource` fornece o assunto (usado pelo Mail). No iPad, a folha é um popover ancorado no centro da tela; sem âncora, o UIKit derruba o app.
- **Dart** (`MethodChannelNativeShare`): `PlatformException`, `MissingPluginException` e resposta nula viram `false`. A tela então **copia o texto para a área de transferência** e avisa num snackbar. O usuário nunca fica sem a informação.
- O texto vem de `SimulationTexts.shareForBuyer`, testado para garantir que não contém MDR nem o líquido do lojista.

## Alternativas consideradas

- **`share_plus`**: resolveria em uma linha e é o que eu usaria num app de time. Aqui o canal é pequeno, mostra o contrato Dart ↔ nativo e evita uma dependência para uma chamada só.
- **Feedback háptico nativo**: o Flutter já expõe `HapticFeedback` (usado ao abrir o resultado); um canal próprio para isso não se justificaria.
- **Locale/moeda do sistema**: o app é pt-BR e real por definição; ler a moeda do aparelho criaria um caso (moeda estrangeira) que o produto não atende.
- **Pigeon**: gera o código tipado dos dois lados. Vale para canais com vários métodos; para um método com dois argumentos, o `MethodChannel` manual é mais fácil de ler.

## Consequências

- O lado Dart é testado com mock do canal: nome do método, formato dos argumentos (sem `subject` quando ausente) e cada tipo de falha.
- O código nativo não tem teste unitário; os dois lados compilam no `scripts/ci.sh` (APK) e no build para o simulador iOS. A execução da folha de compartilhamento precisa de aparelho e não foi validada automaticamente.
