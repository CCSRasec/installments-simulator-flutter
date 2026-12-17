# 0005 — Datas sem hora em UTC, relógio injetado e cronograma D+30

**Status:** aceita

## Contexto

O cronograma de recebimento soma dias a partir da data da venda. Somar `Duration(days: 30)` a um `DateTime` local pode cair uma hora antes ou depois por causa de horário de verão, e um teste que usa `DateTime.now()` muda de resultado conforme o dia em que roda.

## Decisão

- **`CalendarDate`** (`extension type` sobre `DateTime`) representa um dia sem hora, guardado como **meia-noite UTC**. Somar dias em UTC nunca cruza horário de verão; `daysUntil` conta dias de calendário.
- A data da venda é o **dia que o usuário vê no fuso dele**: `CalendarDate.fromLocal(clock())`. Depois disso, tudo é UTC.
- **`Clock`** (`DateTime Function()`) é injetado no `SimulatorCubit`, no `HistoryCubit` e na página de resultado. Nos testes o relógio é fixo (quinta-feira, 15/01/2026).
- **Cronograma**: a parcela `k` vence em `venda + 30·k` dias corridos. Com antecipação, todas entram em `venda + 1` dia.
- **Dias úteis (opcional)**: `WeekdaysCalendar` passa sábado e domingo para segunda. A contagem de dias da antecipação usa as datas já ajustadas.
- O histórico grava o instante da simulação em UTC (ISO 8601 com `Z`) e exibe no fuso local.

## Alternativas consideradas

- **`DateTime` local com `add(Duration)`**: simples, mas sujeito a horário de verão e ao fuso da máquina de CI.
- **Pacote `timezone`**: necessário se o app precisasse de um fuso específico (ex.: sempre o de Brasília). Aqui a data da venda é a do aparelho, e depois disso não há hora envolvida.
- **Feriados nacionais embutidos**: dependem de município (feriados locais), mudam por lei e exigiriam atualização anual. Uma tabela pela metade seria pior que nenhuma.

## Consequências

- **Limitação documentada**: feriados não entram no cálculo. Um vencimento num feriado aparece no próprio feriado (ou na segunda, se for fim de semana). Em produção, o calendário viria do backend da adquirente.
- Os testes passam em qualquer fuso de UTC−12 a UTC+10 (o relógio fixo é 13:00 UTC).
