# 0006 — Persistência local com `shared_preferences` e JSON versionado

**Status:** aceita

## Contexto

Duas coisas precisam sobreviver ao fechamento do app: a tabela de taxas (um objeto pequeno) e as últimas simulações (no máximo 20 itens). Não há consulta, filtro nem relacionamento. Nada disso é dado sensível: não há dado de cartão nem do comprador.

## Decisão

- **`shared_preferences`** com a API assíncrona (`SharedPreferencesAsync`), atrás de um contrato mínimo `KeyValueStore` (`read`, `write`, `remove`).
- Cada repositório grava **um JSON** numa chave com versão: `fee_table.v1` e `history.v1`. Mudança incompatível de formato ganha chave nova.
- A leitura usa **pattern matching** no JSON (`case {'mdrOneShot': final int oneShot, ...}`) e é tolerante:
  - tabela de taxas corrompida ou fora da faixa → volta para a padrão e a chave é apagada;
  - item ilegível do histórico → é pulado sozinho, sem perder os outros (data sem fuso, pagador desconhecido e entrada inválida também contam como ilegíveis).
- O histórico guarda um **retrato** (entrada + totais calculados na hora). Se a tabela de taxas mudar depois, o histórico continua mostrando o que foi simulado. Tocar num item restaura a entrada no simulador, que recalcula com as taxas atuais.
- As chaves têm o prefixo do flavor (`installments.dev.` ou `installments.`), porque no iOS os dois flavors dividem o mesmo bundle ([ADR 0009](0009-flavors.md)).

## Alternativas consideradas

- **drift (SQLite)**: tipagem e migrações ótimas, mas exige geração de código e um banco para 21 registros.
- **hive / isar**: rápidos, mas o histórico de manutenção dos dois teve períodos de abandono; para dados deste tamanho, o ganho de desempenho não aparece.
- **Arquivo JSON próprio com `path_provider`**: daria o mesmo resultado com mais código (escrita atômica, diretório por plataforma).
- **`flutter_secure_storage`**: só faria sentido para dado sensível, que o app não guarda.

## Consequências

- Os repositórios são testados com um `KeyValueStore` em memória; o adaptador real é testado com o `InMemorySharedPreferencesAsync` oficial do pacote.
- O histórico inteiro é regravado a cada inclusão. Com 20 itens isso é irrelevante; com milhares, a escolha seria outra.
- `android:allowBackup="false"` no manifesto: as taxas do lojista não vão para o backup do Google.
