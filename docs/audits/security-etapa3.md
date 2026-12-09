# Auditoria de segurança e privacidade — Etapa 3 (v0.3.0)

Auditor: security-jarvis · Data: 2026-12-09 · Escopo: o que mudou na Etapa 3: `Store.mc` (esquema v3, migração, peso em décimos, `K_UNDO`, `K_LAST_ACTION`), ação da notificação (`WaterReminderApp.mc`, `Feedback.mc`, `WaterLogic.actionId`), `ReminderService.mc`, `Reminder.mc` e `WaterGlance.mc` (escopo `:glance`), `Units.mc` e as conversões em `GoalPickerView.mc`. Também: varredura global de permissões, rede, sensores e logs.
Nenhum código de produção foi alterado. **O programador está mexendo nos mesmos arquivos (Etapa 4):** as linhas citadas são do estado em 2026-12-09 e podem mudar.

## Resumo

| Gravidade | Qtde |
|---|---|
| Crítica | 0 |
| Alta | 0 |
| Média | 0 |
| Baixa | 4 |
| Info | 5 |

Não dá para somar água duas vezes pelo botão da notificação no fluxo normal, e dados forjados ou malformados são recusados. A migração v1/v2→v3 é idempotente e não apaga nada. App continua 100% offline, só com as permissões mínimas e sem logs.

## Situação dos achados da Etapa 2

| Achado | Situação |
|---|---|
| M1 data no futuro congela o dia | **Corrigido**: `WaterLogic.mc:149-151` (`isNewDay` aceita só +1 dia), `Store.mc:149-151` (`lastGoalDay` no futuro vira -1), `WaterLogic.mc:139-144`. Teste `testFutureDates` (`WaterLogicTest.mc:237`). |
| B1 ordem de escrita na virada | **Corrigido**: `K_TOTAL` antes de `K_DAY` (`Store.mc:190-193`). |
| B2 gravação sem tratamento | **Parcial**: `migrate()` está em `try/catch` (`Store.mc:131-136`), mas outras gravações no caminho de abertura não estão (ver B1 abaixo). |
| B3 dia inválido zera o total | **Decidido** e documentado (`Store.mc:180-181`). |
| I3 `:data` sem uso | Agora `:data => 0` é usado de propósito como marca de "toque no corpo" e é recusado por `actionId` (teste `WaterLogicTest.mc:418`). Ok. |
| I5 teto do total | Agora intencional (sem teto na meta, só `TOTAL_MAX`). Ok. |

## Verificações aprovadas

| Item | Resultado |
|---|---|
| Permissões (`manifest.xml:11-14`) | Só `Background` e `Notifications`. Nada de `UserProfile` ainda (Etapa 4 vai pedir: revisar quando entrar). |
| Rede / sensores / settings / logs | Nenhum `Communications`, `makeWebRequest`, `transmit`, `Sensor`, `Position`, `UserProfile`, `Properties`, `System.println` em `source/` nem em `resources*`. `Background.exit(null)` (`ReminderService.mc:28`). |
| Migração v2→v3 (`Store.mc:96-128`) | Retorna cedo se esquema ≥ 3 (`:98-100`). Peso kg→décimos só se o valor estiver em 30..200 (`:120-123`); a faixa nova (300..2000) não se sobrepõe, então repetir não converte duas vezes. Chaves novas só via `fillBool`/`fillNum` (`:124-125`). `K_SCHEMA` é gravado por último (`:127`). Nada é apagado. Teste `testMigrationV2` (`WaterLogicTest.mc:315`). |
| Pilha `K_UNDO` | Lida por `WaterLogic.cleanUndo` (`WaterLogic.mc:96-114`, chamada em `Store.mc:158`): só `Number` em 1..`TOTAL_MAX`, no máximo 5, soma nunca maior que o total. Zerada na virada do dia (`Store.mc:189-192`). Tipo errado → pilha vazia. |
| `K_LAST_ACTION` | Lido com `readNum` (`Store.mc:161`); inválido → -1. |
| Payload da ação (`WaterLogic.mc:212-226`) | Exige `Array` de tamanho 3, os três `Number`, tipo = `ACTION_ADD`, dia = hoje, segundo ≥ 0 e diferente do último usado. `null`, `0`, `String`, dia de ontem e repetição são recusados (testes `WaterLogicTest.mc:414-420`). Só a própria app pode criar essas notificações. |
| Entrega dupla (`onStart` + fila) | O SDK entrega a ação no `onStart` (`:launchedFromNotification`, `WaterReminderApp.mc:21-25`) e pode reenviar mensagens enfileiradas em `registerForNotificationMessages` (`:57-59`). A ação de abertura é processada primeiro (`:52`) e grava `K_LAST_ACTION`; a cópia da fila tem o mesmo segundo e é descartada. `DISMISSED` é ignorado (`:65`). |
| Ordem de escrita da ação | `K_LAST_ACTION` antes de `addWater` (`Store.mc:339-341`): se cair no meio, perde-se uma garrafa, nunca se soma duas vezes. Direção segura. |
| Notificações acumuladas | `showNotification` (`ReminderService.mc:64-70`) não passa `:dismissPrevious`, cujo padrão é `true` (doc SDK 9.3): só existe uma notificação do app por vez, o que reduz botões antigos "vivos". |
| Background | Continua gravando só `K_LAST_REMIND` (`ReminderService.mc:56`). Lê `K_BOTTLE` via `Reminder.bottle()` (`Reminder.mc:119-121`, faixa 100..1500); antes da migração a chave não existe → 500. |
| Glance (`WaterGlance.mc:23-75`) | Só leitura, via `Reminder.todayTotal` e `Reminder.goal` (validados, `Reminder.mc:107-117`). Não grava nada. `goal ≥ 1000`, então sem divisão por zero (`:67`). Funciona com dados v2 antes da migração (chaves 1-3 não mudaram). |
| Faixas das conversões | Todos os destinos são limitados na gravação: `setWeight` 300..2000, `setGoal` 1000..6000, `setBottle` 100..1500 (`Store.mc:305-322`). As grades em oz/lb geram valores dentro disso (`GoalPickerView.mc:44-71`). Sem estouro de inteiro nas contas. |

## Achados

### B1 — Gravações fora do `try` na abertura do app (Baixa)
- **Arquivo:** `source/Store.mc:175` (`refreshDay()` dentro de `load()`, fora do `try` de `:131-136`), `source/WaterReminderApp.mc:52` (`Feedback.addFromAction` → `Store.takeAction`, `Store.mc:340-341`).
- **Problema:** o `try/catch` da Etapa 2 cobre só `migrate()`. Na primeira abertura de cada dia, `refreshDay` grava 3 chaves; aberto pelo botão da notificação, `takeAction`/`addWater` gravam mais 5-8. Se `Storage.setValue` lançar (armazenamento cheio), `getInitialView` falha e o app não abre naquele dia. Probabilidade muito baixa (dados de poucos bytes), impacto alto.
- **Correção sugerida:** envolver em `try/catch` a chamada de `refreshDay()` em `load()` e a de `Feedback.addFromAction(_launch)` em `getInitialView`, seguindo com os valores em memória.

### B2 — Confirmar sem mudar altera o valor salvo (Baixa)
- **Arquivo:** `source/GoalPickerView.mc:44-48, 53, 67, 100-103` (valor inicial arredondado) e `:116, 120, 126` (gravação em `confirm`); `source/Units.mc:44-50` (`toMl`, `toDkg`).
- **Problema:** a tela abre com o valor salvo arredondado para a grade e `confirm` grava o valor convertido de volta, mesmo sem nenhum ajuste. Exemplos: meta 2500 ml em oz → 84 oz → **2484 ml**; garrafa 500 ml → 16 oz → **473 ml**; peso 70,0 kg em lb → 154 lb → **69,9 kg**; peso 69,9 kg em kg → 70 → **70,0 kg**. Os valores ficam dentro da faixa (não há corrupção), mas mudam sem o usuário pedir, e alternar a unidade do relógio pode desviar mais a cada vez.
- **Correção sugerida:** guardar o valor inicial exibido; se `_value` não mudou em `confirm`, não gravar (só fechar). Teste: abrir e confirmar sem mudar mantém meta, peso e garrafa iguais em métrico e imperial.

### B3 — Botão mostra uma garrafa e soma outra (Baixa)
- **Arquivo:** `source/ReminderService.mc:63` (rótulo com `Reminder.bottle()` na hora do lembrete), `source/Store.mc:341` (`addWater(bottle)` com a garrafa da hora do toque).
- **Problema:** se o usuário mudar a garrafa favorita entre o lembrete e o toque, o botão "+500 ml" soma o valor novo. O registro fica diferente do que o usuário escolheu.
- **Correção sugerida:** incluir os ml no payload (`[ACTION_ADD, dia, segundo, ml]`), validar `ml` em `BOTTLE_MIN..BOTTLE_MAX` em `actionId` e somar esse valor. Atualizar o teste de tamanho do array.

### B4 — Desfazer gravado em ordem que permite desfazer duas vezes (Baixa)
- **Arquivo:** `source/Store.mc:288-289` (`undoLast`).
- **Problema:** grava `K_TOTAL` (já reduzido) antes de `K_UNDO`. Se o app cair entre as duas gravações, na próxima abertura a pilha ainda tem o item e o mesmo valor pode ser subtraído de novo. `cleanUndo` limita a soma ao total, então o estrago é no máximo o valor de um registro.
- **Correção sugerida:** em `undoLast`, chamar `saveUndo()` antes de gravar `K_TOTAL` (no pior caso perde-se a chance de desfazer, nunca se subtrai duas vezes). Em `addWater` (`:254-255`) a ordem atual já é a segura.

### I1 — Deduplicação só contra a última ação (Info)
- **Arquivo:** `source/WaterLogic.mc:222`.
- `s == lastSec` só barra a repetição imediata. Uma sequência A, B, A da mesma notificação seria somada de novo. Com `:dismissPrevious` padrão `true` e a mesma mensagem chegando por `onStart` e pela fila sem outra no meio, o cenário é improvável. Para reforçar: passar `:dismissPrevious => true` explicitamente em `ReminderService.mc:64-70` (não depender do padrão) e exigir `s > lastSec` quando `lastSec` for do mesmo dia.

### I2 — Segundo do payload sem checagem de plausibilidade (Info)
- **Arquivo:** `source/WaterLogic.mc:222`.
- `s` só precisa ser ≥ 0. Como só o próprio app gera o payload, não há ataque real. Defesa extra: exigir `Reminder.dayOf(new Time.Moment(s)) == d` e `s <= agora + REMIND_SLACK_S` (feito em `Store.takeAction`, já que `actionId` é puro).

### I3 — Epoch em `Number` 32 bits (Info)
- **Arquivo:** `source/ReminderService.mc:49, 56, 68`, `source/Store.mc:161, 256`, `source/Reminder.mc:39`.
- `Time.now().value()` estoura em 19/01/2038. Depois disso `readNum(…, 0, DAY_MAX, …)` recusa os valores negativos: os lembretes deixam de respeitar "bebeu há pouco" e o botão da notificação para de funcionar (`s < 0`). Sem urgência; registrar. Detalhe de clareza: `DAY_MAX` está sendo usado como limite de epoch; um `EPOCH_MAX` deixaria explícito.

### I4 — Downgrade v3→v2 perde o peso (Info)
- **Arquivo:** `source/Store.mc:98-100, 120-123`.
- Se um app v0.2 rodar sobre dados v3, ele lê o peso 700 como inválido e, ao salvar um peso novo em kg (ex.: 80) com `K_SCHEMA = 3`, ao voltar para v3 a migração não roda e 80 é inválido → padrão 70,0 kg. Loja não faz downgrade; só afeta sideload. Aceitável; documentar.

### I5 — Etapa 4 em andamento (Info)
- `registerForActivityCompletedEvent` e `UserProfile.getUserActivityHistory()` (previstos no CLAUDE.md) ainda não aparecem no código nem no manifest. Quando entrarem: questionar `UserProfile` (ler só duração/tipo, nada gravado além da última atividade contada), validar a nova chave da última atividade e a chave do histórico de 7 dias (array: tipo, tamanho, faixa de cada item) com migração v3→v4. Pedir nova auditoria.

## Pendências de validação no aparelho real
- Conteúdo de `:launchedFromNotification` e de `msg.action` igual ao array enviado (o simulador pode diferir).
- Se a mesma seleção chega pelas duas vias (`onStart` e fila) e em que ordem.
- `:dismissPrevious` padrão `true` nos 5 aparelhos.
