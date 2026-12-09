# Auditoria de segurança e privacidade — v0.6.0

Auditor: security-jarvis · Data: 2026-12-09 · Base: alterações sem commit sobre HEAD (v0.5.0).
Escopo: permissão nova `ComplicationPublisher` (`manifest.xml`, `resources/complications/complications.xml`, `source/Publish.mc`); exceção do `UserProfile.getProfile()` (só `sleepTime`/`wakeTime`); `doNotDisturb`; esquema v5 do `Store` (chaves 31–39, migração v4→v5); escritas do background; ação da notificação noturna (`ACTION_NIGHT = 3`); varredura global de comunicação externa, sensores, settings e logs.
Nenhum código de produção foi alterado. Linhas conforme o estado de 2026-12-09.

## Veredito

**Sem achado bloqueante.** A v0.6.0 continua 100% offline, sem logs, e com leitura validada de todas as chaves novas. A migração v4→v5 é idempotente e não perde dados. O background grava só `K_NIGHT_DAY` e `K_LAST_REMIND`. Do perfil, lê apenas `sleepTime`/`wakeTime`, sem gravar nem exibir. A ação noturna passa pela mesma validação e deduplicação das demais.

Antes da loja há **2 achados importantes**, os dois de transparência, não de código: o texto de privacidade precisa citar a complicação pública e a leitura do horário de sono. Há também 8 achados menores de robustez.

| Gravidade | Qtde |
|---|---|
| Bloqueante | 0 |
| Importante | 2 |
| Menor | 8 |

## Verificações aprovadas

| Item | Resultado |
|---|---|
| Permissões (`manifest.xml:11-16`) | `Background`, `Notifications`, `UserProfile`, `ComplicationPublisher`. A única nova é `ComplicationPublisher`, exigida por `Complications.updateComplication`. Nenhuma de comunicação (`Communications`), posição, sensor ou FC. |
| Comunicação externa | Nenhum `Communications`, `makeWebRequest`, `transmit`, `openWebPage`, `Sensor`, `Position` em `source/` ou `resources*`. Sem `settings/`/`properties` (nada vem do celular, então não há configuração externa a validar). Nenhum `System.println`. O SVG da complicação (`resources/drawables/complication_icon.svg`) não tem referência externa. |
| O que a complicação publica (`Publish.mc:16-20`) | Só um inteiro: `total * 100 / meta` e a unidade `"%"`. Não publica ml, meta, peso, sequência, horário nem nada do perfil. Guardado por `has` (`:12`) e `try` (`:15-22`): falha nunca derruba app nem background. Id estável `0` (`complications.xml:4`). |
| `getProfile()` | Uma única chamada em todo o código: `ReminderService.mc:152`, dentro de `quiet()`. Lê só `p.sleepTime` e `p.wakeTime` (`:156-157`), com `has` para o módulo, a função e os dois campos (`:149, :153`) e checagem de `null` (`:158`). Só compara com a hora atual em `Reminder.inSleep` (`:162`). Nada é gravado (`setValue`) nem exibido. Nenhum outro campo (peso, idade, sexo, altura, FC) é lido. `Workouts.mc` segue lendo só `startTime`/`duration` do histórico. |
| `doNotDisturb` | `(ds has :doNotDisturb) && ds.doNotDisturb` (`ReminderService.mc:146`). Ver M4 para o caso `null`. |
| Background grava só as próprias chaves | `setValue` no background só em `ReminderService.mc:89` (`K_NIGHT_DAY`), `:90` e `:94` (`K_LAST_REMIND`). `Reminder`, `Workouts`, `Publish`, `WaterGlance` e `WaterReminderApp` (partes de background/glance) não gravam nada. O total (`K_TOTAL`) nunca é gravado pelo background. `K_REG_AT` é gravado **pelo app** (`Store.mc:632`), não pelo background; o comentário de `ReminderService.mc:17` está correto. |
| DND/sono/treino não gravam | `shouldRemind` devolve `DECIDE_NONE` antes de qualquer escrita (`Reminder.mc:297-299`); o chamador só grava depois de decidir (`ReminderService.mc:83-94`). |
| Noturna uma vez por dia | `K_NIGHT_DAY` comparado com hoje (`ReminderService.mc:82`) e gravado **antes** de mostrar (`:89-91`): na pior falha some uma noturna, nunca aparecem duas. Um disparo mostra no máximo uma notificação (`return` em `:92`). |
| Ação `ACTION_NIGHT` (`WaterLogic.mc:280-297`) | Payload `[tipo, dia, seg, ml]` com 4 itens, todos `Number`; tipo em lista fechada {1, 2, 3}; `dia == hoje` (não soma depois da meia-noite); `seg >= 0` e `!= K_LAST_ACTION`; ml em `BOTTLE_MIN..BOTTLE_MAX`. `K_LAST_ACTION` gravado antes de somar (`Store.mc:477-479`). Toque no corpo (`:data => 0`) é recusado. `:dismissPrevious => true` (`ReminderService.mc:135`) deixa só uma notificação viva. Testes: `WaterLogicTest.mc:302-303`, `:616-629`. |
| Migração v4→v5 (`Store.mc:161-178`) | Idempotente: o histórico de 30 dias é mantido como está (`cleanHistory` aceita 30 ou 7), `K_HIST_ML` só é criado se não for array, `K_LIFETIME` só é preenchido se inválido, `K_GOAL_DAYS` só se ausente, `K_MEDALS` só ganha bits (OR). `K_SCHEMA` é gravado por último. Esquema mais novo (downgrade) não é tocado (`:124-126`). Toda a migração está em `try` (`:182-187`). Teste de reexecução: `WaterLogicTest.mc:336-339`. |
| Validação das chaves novas na leitura | `K_NIGHT_DAY` 0..DAY_MAX (`ReminderService.mc:82`); `K_REG_AT` 0..DAY_MAX (`Store.mc:630`, `WaterGlance.mc:164`); `K_PACE` Boolean, ausente = ligado (`Store.mc:225`, `ReminderService.mc:81`); `K_HIST_ML` 30 itens em −1..TOTAL_MAX (`Store.mc:214`); `K_LIFETIME` 0..LIFE_MAX (`:216`); `K_BEST_DAY_ML` 1..TOTAL_MAX e `K_BEST_DAY` 0..DAY_MAX, descartados juntos se um deles for inválido (`:217-222`); `K_GOAL_DAYS` 0..STREAK_MAX (`:223`); `K_MEDALS` 0..31 (`:224`). Valor inválido vira o padrão daquele campo sem apagar os outros. |
| Arrays de tamanho errado | `cleanHistory` (`WaterLogic.mc:303-318`): tamanho diferente de 30 e 7 → tudo −1; item não numérico ou fora da faixa → −1. Saída sempre com 30 itens, então os índices de `AchievementsView.mc:109-110` são seguros. Teste: `WaterLogicTest.mc:675-682`. |
| Datas no futuro | `K_HIST_DAY` no futuro → rola de novo (`WaterLogic.mc:341-343`); `oldDay` > hoje+1 → histórico vazio, não inventado (`:326-327`); `K_LAST_REMIND`/`K_LAST_LOG` no futuro não bloqueiam (`Reminder.mc:223-229`) nem empurram o "próximo" do glance (`:325-328`); `K_NIGHT_DAY` no futuro não bloqueia a noturna de hoje (comparação por igualdade). Exceções: M2 e M3. |
| Totais do dia fechado contados uma vez | Vida, melhor dia e dias com meta só dentro de `shouldRoll` e depois de gravar `K_HIST_DAY` (`Store.mc:264-286`); só se `day < t` e `total > 0`. Uma interrupção perde, nunca duplica. |
| Marcos | Nunca apagados (OR em `Store.mc:174-176` e `:312-316`); gravados antes da animação (`:391`). |

## Achados

### I1 — Importante: a complicação é pública e o texto de privacidade não diz isso
- **Arquivo:** `resources/complications/complications.xml:4` (`access="public"`), `source/Publish.mc:17-20`, `CHANGELOG.md:21`.
- **O que expõe e a quem:** o % do dia (só esse número) passa a ser legível por **qualquer** app com `ComplicationSubscriber` instalado no relógio: mostradores Connect IQ de terceiros e o Face It. O nosso app não envia nada para fora. Mas um mostrador de terceiro que tenha também permissão `Communications` poderia, em tese, mandar esse % para o celular dele. O dado é pouco sensível (sem ml, meta, peso ou horário), mas é um dado de hábito de saúde.
- **É o mínimo?** Sim. `ComplicationPublisher` é a única forma de publicar, e o conteúdo já é o menor útil. `access="public"` é o que permite o uso por mostradores de terceiros e pelo Face It, que é o objetivo de produto (CLAUDE.md, item 11). Pedir ao `connectiq-specialist` que confirme se `protected` restringiria aos apps do mesmo desenvolvedor. Se restringir, `public` continua sendo a escolha certa para esse objetivo.
- **Problema:** `CHANGELOG.md:21` diz "nenhum dado sai do relógio" ao lado da permissão. Para o nosso app é verdade, mas o texto não avisa que outros apps no relógio podem ler o %.
- **Correção sugerida (só texto, Etapa 5):** na página da loja e no CHANGELOG, algo como: "O app não se conecta a nada. Se você usar um mostrador compatível com complicações, ele pode exibir o seu progresso do dia em % (só esse número). Nenhum outro dado é compartilhado." Opcional: um ajuste "Mostrar no mostrador" (padrão ligado) que faça `Publish.update` publicar `null`/0 quando desligado. Não é necessário para a loja.

### I2 — Importante: a leitura do horário de sono não está no texto de privacidade
- **Arquivo:** `source/ReminderService.mc:142-163`; `CHANGELOG.md:54` (0.5.0) e seção 0.6.0 (`:19`).
- **Problema:** a permissão `UserProfile` agora serve a dois usos: histórico de atividades (início e duração) e horário de dormir/acordar. O CHANGELOG da 0.6.0 cita o comportamento ("nenhum lembrete … no horário de sono") mas não o diz no bloco de permissões. O último texto de privacidade (0.5.0) diz "somente início e duração dos treinos", o que deixa de ser verdade.
- **Correção sugerida:** na loja e no CHANGELOG: "UserProfile: início e duração dos treinos (meta inteligente e pergunta pós-treino) e o horário de sono configurado no relógio (para não lembrar enquanto você dorme). Nada disso é gravado, exibido ou enviado." Atualizar também o comentário de `Workouts.mc:6` (ver M7).

### M1 — Menor: `K_GOAL_DAYS` corrompido não é reparado na migração e é guardado sem uso
- **Arquivo:** `source/Store.mc:170-172`, `:223`, `:281-284`.
- **Problema:** a migração só preenche `K_GOAL_DAYS` quando ele é `null`. Se existir com tipo errado (ex.: string), a leitura devolve 0 (`:223`) e as viradas seguintes contam a partir de 0, perdendo os dias migrados. Além disso, a chave está marcada "kept for future use" (`:44`): as Estatísticas calculam os dias com meta pelo histórico (`AchievementsView.mc:160`). É um dado gravado sem uso.
- **Correção sugerida:** trocar a condição por `!(v instanceof Number && v >= 0 && v <= STREAK_MAX)` antes de recalcular por `goalDays(h, -1)[0]`. Ou remover a chave até ela ser usada (minimização).

### M2 — Menor: `K_BEST_DAY` no futuro é aceito e exibido
- **Arquivo:** `source/Store.mc:218`; exibição em `source/AchievementsView.mc:162-174`.
- **Problema:** `bestDay` é validado só em 0..DAY_MAX. Pelo fluxo normal ele é sempre `< hoje` (`Store.mc:272, 277`). Com dado corrompido ou relógio adiantado e depois corrigido, "Melhor dia" mostra uma data futura.
- **Correção sugerida:** em `load()`, descartar o par (`bestDayMl = bestDay = -1`) se `bestDay > today()`, como já é feito com `lastGoalDay` (`:200-202`).

### M3 — Menor: `K_REG_AT` no futuro nunca é corrigido
- **Arquivo:** `source/Store.mc:629-633`; uso em `source/Reminder.mc:336`.
- **Problema:** `syncReminder` só registra de novo quando `K_REG_AT < 0`. Se o relógio voltar no tempo, `K_REG_AT` fica no futuro e `nextRemind` usa a base sem alinhar (`regAt < base` falso). O glance mostra um "próximo lembrete" impreciso até o usuário mudar o intervalo. Sem risco de segurança, só de exibição.
- **Correção sugerida:** tratar `K_REG_AT > agora` como inválido na condição de `:629-630`, o que força um novo registro.

### M4 — Menor: `doNotDisturb == null` derruba a decisão inteira do disparo
- **Arquivo:** `source/ReminderService.mc:146`.
- **Problema:** se algum firmware expuser o campo com valor `null`, `true && null` lança exceção. O `try` de `onTemporalEvent` (`:27-30`) segura, mas nenhum lembrete sai naquele aparelho (falha silenciosa e permanente). O `try` de `onActivityCompleted` (`:56`) também segura, com o mesmo efeito na pergunta pós-treino.
- **Correção sugerida:** `if ((ds has :doNotDisturb) && ds.doNotDisturb == true)`.

### M5 — Menor: deduplicação da ação só barra o último horário
- **Arquivo:** `source/WaterLogic.mc:292`.
- **Problema:** é o mesmo I1 da Etapa 3, aceito na Etapa 4. Com a noturna há um tipo a mais de notificação compartilhando `K_LAST_ACTION`, mas `:dismissPrevious => true` (`ReminderService.mc:135`) mantém uma só notificação viva, então uma sequência A, B, A segue improvável.
- **Correção sugerida (opcional):** aceitar só `s > lastSec` quando `lastSec` for de hoje. Com o relógio voltando no tempo, isso pode recusar um botão legítimo; manter como está é aceitável.

### M6 — Menor: complicação fica com o % de ontem quando os lembretes estão desligados
- **Arquivo:** `source/ReminderService.mc:31-36`; `source/Store.mc:634-636`.
- **Problema:** a virada do dia na complicação, com o app fechado, depende do evento temporal. Com os lembretes desligados o evento é apagado, e o mostrador continua com o % de ontem até o app ser aberto. É um problema de integridade do dado exibido, não de privacidade.
- **Correção sugerida:** documentar a limitação, ou manter um evento temporal longo (ex.: 60 min, sem notificação) só para publicar enquanto houver assinante. Decisão de produto e bateria: levar ao `performance-auditor`.

### M7 — Menor: comentário desatualizado sobre `getProfile()`
- **Arquivo:** `source/Workouts.mc:6` ("never UserProfile.getProfile()").
- **Problema:** a regra mudou na v0.6.0, e o comentário pode induzir um futuro revisor a erro (ou induzi-lo a remover a checagem de sono).
- **Correção sugerida:** "Workouts never calls getProfile(); ReminderService.quiet() reads only sleepTime/wakeTime (CLAUDE.md)."

### M8 — Menor: faltam testes de dados inválidos das chaves v5
- **Arquivo:** `source/WaterLogicTest.mc` (`testInvalidValues`, `:415-433`).
- **Problema:** o código valida corretamente, mas nenhum teste cobre `K_HIST_ML` com tamanho errado via `Store.load`, `K_MEDALS` > 31, `K_BEST_DAY_ML` sem `K_BEST_DAY`, `K_LIFETIME` negativo, `K_GOAL_DAYS` com tipo errado, `K_PACE` não booleano nem `K_NIGHT_DAY`/`K_REG_AT` inválidos.
- **Correção sugerida:** um teste `testInvalidV5` que grave esses valores, chame `Store.load()` e confira os padrões. Incluir M1 e M2 nele.

## Observações (sem ação)
- O valor publicado não tem teto (`Publish.mc:16`): pode passar de 100 (até ~9999). Não é risco. Por consistência com o histórico, pode ser limitado a `WaterLogic.PCT_MAX` (999). Na lista `<range>` (`complications.xml:6-10`), 100 é só referência de escala.
- `getProfile()` carrega o objeto de perfil inteiro na memória do background, mas o código só toca os dois campos e o objeto é descartado ao fim do disparo. Não há forma mais restrita na API.
- As notificações (lembrete, pós-treino e noturna) são locais ao relógio e mostram só progresso, quanto falta e a sequência do recorde. Nada do perfil aparece nelas.
- A chave do desenvolvedor não está no diff, e `.gitignore` segue cobrindo-a.
