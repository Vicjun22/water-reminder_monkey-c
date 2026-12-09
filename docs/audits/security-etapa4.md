# Auditoria de segurança e privacidade — Etapa 4 (v0.4.1)

Auditor: security-jarvis · Data: 2026-12-09 · Escopo: o que entrou na Etapa 4 e na revisão de navegação: permissão `UserProfile`, `Workouts.mc` (app e background), meta inteligente (`WaterLogic.smartMl/smartPlan`, `Store.applySmart/setSmart`, `Reminder.goalToday`), pergunta pós-treino (`ReminderService.onActivityCompleted`, payload `ACTION_POST`), histórico de 7 dias (`K_HISTORY`), esquema v4 e migração v3→v4. Também confere as correções B1–B4 da Etapa 3 e repete a varredura global (rede, sensores, settings, logs).
Nenhum código de produção foi alterado. Linhas conforme o estado de 2026-12-09.

## Resumo

| Gravidade | Qtde |
|---|---|
| Crítica | 0 |
| Alta | 0 |
| Média | 0 |
| Baixa | 4 |
| Info | 7 |

O teto de +1500 ml/dia está garantido em todos os caminhos de escrita e leitura. Um mesmo treino não entra duas vezes na meta no fluxo normal, e a água somada pelo botão pós-treino (total) não se confunde com o extra da meta. Do perfil, o app só lê início e duração das atividades e não exibe nenhum desses dados. Também não os envia para fora. A única coisa gravada é o horário de início do último treino contado. A migração v3→v4 é idempotente e não apaga nada. As correções B1–B4 da Etapa 3 estão certas. O app continua 100% offline e sem logs.

## Situação dos achados da Etapa 3

| Achado | Situação |
|---|---|
| B1 gravações fora do `try` na abertura | **Corrigido**: `refreshDay()` em `try` (`Store.mc:195-199`), `applySmart()` em `try` (`WaterReminderApp.mc:49-52`), `Feedback.addFromAction(_launch)` em `try` (`WaterReminderApp.mc:56-60`). Resta o caminho com o app já aberto (ver I4). |
| B2 confirmar sem mudar altera o valor | **Corrigido**: `_initial` guardado (`GoalPickerView.mc:97`); `storedValue()` devolve `null` se nada mudou (`:178-191`); no peso, valor salvo sem mudança é mantido sem conversão (`:182`). A meta por peso ainda é reaplicada ao confirmar, por decisão de produto. |
| B3 botão mostra uma garrafa e soma outra | **Corrigido**: os ml vão no payload (`ReminderService.mc:89, 96`), são validados em `BOTTLE_MIN..BOTTLE_MAX` (`WaterLogic.mc:233-237`) e somados por `takeAction` (`Store.mc:370-378`). Payload antigo de 3 itens é recusado (teste `WaterLogicTest.mc:424`). |
| B4 desfazer duas vezes | **Corrigido**: `saveUndo()` antes de `K_TOTAL` (`Store.mc:324-325`). |
| I1 deduplicação | **Parcial**: `:dismissPrevious => true` agora é explícito (`ReminderService.mc:94`); `s == lastSec` continua (`WaterLogic.mc:234`). Aceitável. |
| I2, I3, I4 | Sem mudança; continuam válidos como Info. |
| I5 Etapa 4 | Auditado neste relatório. |

## Verificações aprovadas

| Item | Resultado |
|---|---|
| Permissões (`manifest.xml:11-15`) | `Background`, `Notifications`, `UserProfile`. A `UserProfile` é exigida por `UserProfile.getUserActivityHistory()` e não há API alternativa sem permissão que forneça a duração do treino. Justificada (ver I1 sobre transparência). |
| Dados do perfil lidos | Só `UserActivity.startTime` e `.duration` (`Workouts.mc:27-28`). Não chama `getProfile()`: peso, sexo, idade, altura, FC não são lidos. O peso continua digitado pelo usuário. |
| Dados do perfil gravados/exibidos | Gravados: só `K_SMART_LAST` (epoch do início do último treino contado, `Store.mc:400`) e `K_SMART_EXTRA` (ml). Nada do treino aparece na tela, na notificação ou no glance; o corpo da notificação pós-treino mostra só total/meta (`ReminderService.mc:86-87`). |
| Rede / sensores / settings / logs | Nenhum `Communications`, `makeWebRequest`, `transmit`, `Sensor`, `Position`, `Properties`, `onSettingsChanged`, `System.println` em `source/` ou `resources*`. Sem `settings/`. `Background.exit(null)` nos dois eventos (`ReminderService.mc:30, 46`). |
| Robustez da leitura do histórico | `has` para `UserProfile` e `getUserActivityHistory` (`Workouts.mc:20`); `startTime`/`duration` nulos ignorados (`:29`); duração ≤ 0 ignorada (`:35`); qualquer exceção → lista vazia (`:41-43`). |
| Teto da meta inteligente | `smartPlan` limita a `[0, SMART_MAX]` (`WaterLogic.mc:306`); leitura de `K_SMART_EXTRA` limitada a `0..1500` no app (`Store.mc:180`) e no background (`Reminder.mc:136`); zerado na virada do dia (`Store.mc:217, 221`). Meta do dia ≤ 6000 + 1500. O extra só vale com o toggle ligado (`Store.mc:232`, `Reminder.mc:129-131`). |
| Treino contado duas vezes | `a[0] > lastStart` e `last = max` (`WaterLogic.mc:299-303`); `lastStart` é epoch absoluto, então serve para qualquer dia. Desligar e religar no mesmo dia não reconta (`smartExtra`/`smartLast` preservados). Teste `WaterLogicTest.mc:490-494`. Pós-treino soma água ao total, a meta inteligente soma à meta: eixos distintos, sem dupla contagem. |
| Pós-treino | Só com lembretes ligados (`ReminderService.mc:37`, e o evento é removido quando desligados, `Store.mc:506-518`). Payload `[ACTION_POST, dia, seg, ml]` passa pela mesma validação e pelo mesmo `K_LAST_ACTION` do lembrete (`WaterLogic.mc:233-234`): um botão vale uma vez, só no dia. Com `:dismissPrevious`, a pergunta substitui o lembrete pendente. O background continua gravando só `K_LAST_REMIND`; o pós-treino não grava nada. |
| Esquema v4 / migração (`Store.mc:104-144`) | `SCHEMA_VERSION = 4` (`:13`). Passo v3→v4 só cria `K_SMART` (false) e `K_HISTORY` (7 × -1) quando ausentes/inválidos (`:136-141`); `K_SCHEMA` por último (`:143`). Passo v2→v3 é repetido, mas é idempotente (faixas de peso disjuntas, `fill*`). Nada apagado. Teste `WaterLogicTest.mc:546-579`. |
| `K_HISTORY` corrompido | `cleanHistory` (`WaterLogic.mc:244-258`): sempre 7 `Number` em `-1..999`; tipo/tamanho errado → tudo -1; item ruim → -1. `rollHistory` mantém 7 itens e trata dia inválido/futuro (`:263-278`). `AchievementsView.mc:60-68` só desenha `p > 0`. Teste `WaterLogicTest.mc:445-472`. |
| Glance | Usa `Reminder.goalToday` (validado) e não grava nada (`WaterGlance.mc:28`). |

## Achados

### B1 — Ordem de escrita em `applySmart` permite contar treinos duas vezes (Baixa)
- **Arquivo:** `source/Store.mc:399-400`.
- **Problema:** grava `K_SMART_EXTRA` (já somado) antes de `K_SMART_LAST`. Se o app cair entre as duas gravações, na próxima abertura `smartPlan` recebe o extra novo com o `lastStart` antigo e soma os mesmos treinos de novo. O teto de 1500 limita o estrago, mas a meta do dia fica maior que o devido. É o mesmo padrão do B4 da Etapa 3.
- **Correção sugerida:** gravar `K_SMART_LAST` antes de `K_SMART_EXTRA` (no pior caso perde-se um treino, nunca se conta duas vezes).

### B2 — Duração sem limite superior; estouro em `smartMl` (Baixa)
- **Arquivo:** `source/Workouts.mc:34-37`, `source/WaterLogic.mc:283-289`.
- **Problema:** a duração só precisa ser > 0. `durSec * 500` estoura o `Number` de 32 bits acima de ~4.294.967 s (~49 dias) e pode virar um valor negativo, que é somado a `e` e apaga o extra dos outros treinos do dia (o `clamp` final segura em 0..1500, então o teto continua garantido, mas o resultado fica errado). Uma atividade absurda e plausível (GPS esquecido ligado por 10 h) já satura o teto sozinha.
- **Correção sugerida:** em `Workouts.list`, descartar `d > 86400` (ou limitar a, por exemplo, 6 h). Em `smartMl`, `clamp(durSec, 0, 86400)` antes da multiplicação. Teste com `smartMl(0x7FFFFFFF)` e com dois treinos, um deles absurdo.

### B3 — `K_SMART_LAST` ou início de treino no futuro congela a meta inteligente (Baixa)
- **Arquivo:** `source/Store.mc:181` (aceita `0..DAY_MAX`), `source/WaterLogic.mc:299-303`.
- **Problema:** um valor corrompido grande, ou um treino gravado com o relógio adiantado (antes de sincronizar a hora), deixa `lastStart` no futuro, e nenhum treino real é contado até essa data. Com `0x7FFFFFFF`, nunca mais. É o mesmo padrão do M1 da Etapa 2, com impacto menor (falha para o lado seguro: a meta não sobe).
- **Correção sugerida:** em `load()`, se `smartLast > Time.now().value() + 3600`, tratar como inválido e recalcular o dia do zero (`smartPlan(acts, day, -1, 0)`), sem somar ao extra atual. Em `smartPlan`, ignorar atividades com `a[0] > agora`.

### B4 — Background monta o histórico inteiro na memória (Baixa)
- **Arquivo:** `source/Workouts.mc:18-45`, chamado por `lastDuration` (`:49-50`) em `ReminderService.mc:38`.
- **Problema:** o background tem 64 KB. `list()` cria um array de 3 itens para cada atividade do histórico, inclusive as de semanas atrás, só para achar a mais recente. Falta de memória não é capturável por `try/catch` em Monkey C: o serviço cai e a pergunta pós-treino some. Não há perda de dados, só de disponibilidade. Como o tamanho do histórico varia por aparelho, é preciso medir.
- **Correção sugerida:** em `lastDuration`, iterar direto o `UserActivityHistoryIterator` guardando só `best`/`dur`, sem montar a lista. No app, `list()` pode filtrar já na leitura (só o dia de hoje). Medir o pico no simulador com histórico cheio (performance-auditor).

### I1 — Permissão `UserProfile` pedida para uma função opcional (Info)
- **Arquivo:** `manifest.xml:14`.
- A permissão é concedida na instalação mesmo com a meta inteligente desligada (padrão) e dá acesso também ao perfil completo (peso, sexo, ano de nascimento, FC). O código não usa nada disso. A pergunta pós-treino usa o histórico com o toggle desligado, só para decidir se pergunta, e não grava nada.
- **Sugestão:** na descrição da loja, dizer o que é lido (início e duração das atividades, só no relógio) e que nada sai do aparelho. Registrar no CLAUDE.md a regra "nunca chamar `UserProfile.getProfile()`". Revisar essa regra em toda auditoria.

### I2 — Heurística da época Garmin expira em 2031 (Info)
- **Arquivo:** `source/Workouts.mc:13-14, 31-33`.
- Valores na época Garmin ultrapassam `UNIX_2011` a partir de 31/12/2030. Depois disso não são deslocados e parecem ser de ~20 anos atrás: treinos deixam de contar e a pergunta pós-treino passa a usar duração desconhecida (-1, pergunta sempre). A falha vai para o lado seguro. Confirmar no aparelho real qual época cada firmware usa e trocar a heurística por "se o valor deslocado cair a menos de 2 dias de agora, deslocar".

### I3 — Virada de dia interrompida duplica um dia no histórico (Info)
- **Arquivo:** `source/Store.mc:212-213` (grava `K_HISTORY` antes de `K_TOTAL`/`K_DAY`, `:219-222`).
- Se `setValue` falhar depois de `K_HISTORY` e antes de `K_DAY`, a próxima abertura rola o histórico de novo com o mesmo dia, o que duplica (ou zera) um dia e descarta o mais antigo. É só cosmético e exige falha de gravação. Correção: gravar o dia a que o histórico se refere (`K_HIST_DAY`) e só rolar se `K_HIST_DAY < hoje`.

### I4 — Ação de notificação com o app aberto fora do `try` (Info)
- **Arquivo:** `source/WaterReminderApp.mc:74` (`onNotification` → `Feedback.addFromAction`), `source/Store.mc:381-385` (`setSmart`, chamado em `OptionsMenu.mc:108`).
- Uma falha de `Storage.setValue` nesses caminhos derruba o app aberto, mas ele volta a abrir normalmente, porque a abertura está protegida (B1 da Etapa 3). Opcional: o mesmo `try/catch`.

### I5 — Pergunta pós-treino pode usar a duração do treino anterior (Info)
- **Arquivo:** `source/Workouts.mc:49-63`.
- Se o treino recém-terminado ainda não estiver no histórico quando o evento chega, e outro tiver terminado há menos de 2 h, usa-se a duração errada: um treino curto anterior impede a pergunta. Não afeta dados. Validar no aparelho a ordem "evento × gravação no histórico".

### I6 — Ligar/desligar a meta inteligente não reavalia a sequência (Info)
- **Arquivo:** `source/Store.mc:381-385`.
- Ao desligar, a meta do dia cai. Se o total já a atinge, a sequência só é contada na próxima adição de água ou na próxima abertura. Isso não corrompe dados. Sugestão: chamar `evaluateGoal()` em `setSmart`, o que já está coerente com "subir depois não desconta".

### I7 — Horário de treino guardado (Info)
- **Arquivo:** `source/Store.mc:37, 400`.
- `K_SMART_LAST` guarda o epoch de início do último treino contado. É um dado pessoal mínimo, local, necessário para a idempotência e nunca exibido. Aceitável. Alternativa mais enxuta: guardar só o maior `startTime` do dia e apagá-lo na virada.

## Pendências de validação no aparelho real
- Época de `UserActivity.startTime` em cada firmware (I2).
- Se `onActivityCompleted` chega antes ou depois de a atividade entrar em `getUserActivityHistory` (I5).
- Pico de memória do background com histórico cheio nos 5 aparelhos (B4).
- Texto do pedido de permissão `UserProfile` mostrado na instalação pelo Connect IQ Store.
