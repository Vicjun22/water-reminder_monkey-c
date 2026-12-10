# Auditoria de segurança e privacidade — v1.1.0

Auditor: JARVIS (security-jarvis) · Data: 2026-12-10
Base: alterações sem commit comparadas com `HEAD` = `0be5131` (1.0.0).
Escopo: `manifest.xml`, `monkey.jungle`, `source/*.mc` (Store esquema v6, Reminder, ReminderService, WaterReminderApp, TodayLog, QuickMenu, NotifMenu, OptionsMenu, Feedback, GoalPickerView, WaterGlance, Publish), strings dos 6 idiomas, testes `WaterLogicTest.mc`.
Código de produção não foi alterado.

## Veredito

**Aprovado para a loja quanto a segurança e privacidade.** Nenhum achado bloqueante e nenhum importante. Há 5 achados menores, todos de robustez ou de defesa extra; nenhum expõe dado ou abre conexão.

## Verificações sem achado

| Item | Resultado | Onde |
|---|---|---|
| Permissões | Iguais às da 1.0.0: `Background`, `Notifications`, `UserProfile`, `ComplicationPublisher`. O diff do manifest só mexe em produtos, idiomas e `minApiLevel` | `manifest.xml:72-77` |
| Aparelhos | 66 `iq:product` (contado). Nenhum código depende de ID: sons e pontos vêm do `monkey.jungle` (`Caps`) e o ícone de pastas `resources-iconNN` | `manifest.xml:5-70`, `monkey.jungle` |
| `minApiLevel` 5.1.0 | `Notifications` (5.1.0) é o piso. APIs mais novas ou opcionais são checadas com `has`: `Menu2.setFooter`, `WatchUi.showToast`, `firstDayOfWeek`, `doNotDisturb`, `registerForActivityCompletedEvent`, `Complications` | `AddWaterMenu.mc:24`, `NotifMenu.mc:91,287`, `ReminderService.mc:164`, `Store.mc:793`, `Publish.mc:12` |
| Idiomas | `deu`, `fre`, `ita` com 116 strings cada, 9 em `scope="background"` e 9 em `scope="glance"`, iguais ao inglês. Os marcadores `$n$` batem nos 6 idiomas (`ConfirmLogDelete`, `HintHold`, `ReminderBody`, `NightBody`, `NightRecordBody`). Nenhuma lógica depende do idioma | `resources-*/strings/strings.xml` |
| Comunicação externa | Nenhum uso de `Communications`, `makeWebRequest`, `openWebPage`, `makeReviewTokenRequest`/`startUserReview`, BLE, `Sensor`, `Position`, `Properties` ou settings vindos do celular. O pedido de avaliação continua fora, como manda o CLAUDE.md | busca em `source/`, `resources*/` |
| Dados pessoais | Nada novo. `getProfile()` continua só em `ReminderService.quiet()` e só para `sleepTime`/`wakeTime`, sem gravar nem exibir. Os nomes dos dias vêm de `Gregorian.info` e o primeiro dia da semana de `DeviceSettings`; nenhum dos dois é dado pessoal e nada disso é gravado | `ReminderService.mc:162-181`, `NotifMenu.mc:89-108` |
| Logs | Nenhum `System.println` no código | busca em `source/` |
| Background só lê o necessário | Lê `K_QUICK` (por `Reminder.quick`, limitado a 30 itens), `K_NOTIF_DAYS`, `K_PAUSE_DAY` e grava **só** `K_NIGHT_DAY` e `K_LAST_REMIND`. As chaves novas nunca são gravadas fora do app | `ReminderService.mc:74,99-104,142`, `Reminder.mc:188-262` |
| Glance | Só leitura, tudo por `Reminder` | `WaterGlance.mc:156-215` |
| Migração v5→v6 | Idempotente: `K_LOG` só é criado se ainda não for array; `K_UNDO` só é apagado **depois** de `K_LOG` gravado; o esquema 6 é gravado por último; falha no meio é refeita na próxima abertura (`load` captura a exceção). Esquema maior (downgrade) não é tocado. Testado (`testMigrationV6`, inclusive a retentativa) | `Store.mc:180-190`, `Store.mc:194-199` |
| `K_LOG` (41) | `cleanLog`: só `Number`, `> 0`, minuto ≤ 1440, ml > 0; no máximo 30 (ficam os mais novos); se a soma passa do total, descarta os mais antigos até caber (a diferença vira "Antes"). Sem estouro: 1440 × 65536 + 65535 < 2³¹. Testado com string, negativo, zero, minuto 1441 e soma maior que o total | `WaterLogic.mc:118-160`, `WaterLogicTest.mc:100-106` |
| Apagar registro | Confere a virada do dia antes (`refreshDay()` → retorna 0); procura pelo valor; grava **lista → total** (uma interrupção transforma o registro em "Antes", nunca apaga duas vezes); depois `K_LAST_LOG`, `uncountToday`, `publish`. A confirmação sem efeito fecha a lista. O "-N ml" do desfazer não é desfazível (`showNotice(..., false)`), então um segundo BACK não apaga o registro anterior | `Store.mc:452-487`, `TodayLog.mc:125-133`, `MainView.mc:210-224` |
| `K_QUICK` (40) | `cleanQuick`: só `Number` em 50–1500, ordenado, sem repetidos, no máximo 6, laço limitado a 30 itens; vazio ou inválido → lista padrão da unidade; `saveQuick` nunca grava lista vazia; remover sempre deixa um valor | `Reminder.mc:188-224`, `Store.mc:663-699` |
| `K_NOTIF_DAYS` (42) / `K_PAUSE_DAY` (43) | Máscara lida em 0–127 (fora disso → todos os dias); o menu recusa máscara vazia (`setDays`) e marca o dia de novo. A pausa vale só se `pauseDay == hoje`, então um dia inválido ou no futuro não tem efeito. O passo 1b vale para lembrete comum, noturna e pós-treino, sem gravar nada | `Reminder.mc:247-262`, `Store.mc:616-644`, `NotifMenu.mc:276-288`, `ReminderService.mc:57-58,74-76` |
| Segundo botão da notificação | Os dois botões levam o mesmo `[tipo, dia, seg, ml]`, com o mesmo `seg`. `takeAction` grava `K_LAST_ACTION` **antes** de somar: o segundo toque é ignorado, e uma interrupção perde a ação em vez de duplicar. O ml aceito fica entre `QUICK_MIN` (50) e `BOTTLE_MAX` (1500); tipo, dia e tamanho do array são validados; tocar no corpo (`:data => 0`) é ignorado. Testado | `ReminderService.mc:137-158`, `WaterLogic.mc:326-343`, `Store.mc:532-540`, `WaterLogicTest.mc:641-651` |
| Copo pequeno | Vem da lista validada; `-1` (sem copo diferente da garrafa) → só um botão | `Reminder.mc:228-236`, `ReminderService.mc:142-145` |

## Achados

### Bloqueantes
Nenhum.

### Importantes
Nenhum.

### Menores

**M1 — `K_LAST_LOG` continua apontando para um registro apagado quando não sobra registro com hora.**
`source/Store.mc:470-478`. Se o usuário apaga o único registro de hoje com hora conhecida (caso típico: adicionou por engano e desfez na hora), o laço não acha outra entrada e o valor antigo fica. Resultado: o lembrete fica calado por até um intervalo ("registrou há pouco") e o "próximo lembrete" do glance é empurrado por causa de um gole que não existe mais. Na 1.0.0 o desfazer nem mexia nessa chave, então não é regressão; não há risco de dado, só de comportamento.
Correção: quando o laço não achar entrada com hora, apagar `K_LAST_LOG` (`Application.Storage.deleteValue(Reminder.K_LAST_LOG)`; ausente = nunca, já tratado no background e no glance). Outra opção é guardar o `K_LAST_LOG` anterior em uma chave nova e restaurá-lo. Acrescentar o caso em `testStoreLog`.

**M2 — Máscara de dias `0` vinda do Storage é aceita, mesmo sendo um valor que o app nunca grava.**
`source/Reminder.mc:251-253` (`readNum(K_NOTIF_DAYS, 0, DAYS_ALL, DAYS_ALL)`), usado em `Store.mc:246`. A decisão do comandante ("máscara vazia = lembretes desligados") é segura, porque falha calada e não incomoda. Mas contraria a regra "dados inválidos são corrigidos para o padrão daquele campo". Com o Storage corrompido para 0, os Ajustes mostram lembretes "Ligados", os dias como "0 dias" (`NotifFmt.daysLabel` → `Units.days(0)`) e nada dispara, sem aviso.
Correção: ler com `lo = 1` (0 → `DAYS_ALL`), igual ao 500 inválido já testado, e ajustar o teste `!Reminder.dayActive(0, -1, 102)` para cobrir só a função pura. Se o comandante preferir manter o 0 como desligado, pelo menos mostrar "Desligado" no sub-rótulo de Notificações.

**M3 — Idempotência da ação da notificação compara só com o último `seg` (`==`).**
`source/WaterLogic.mc:338`, `source/Store.mc:533-538`. Com `:dismissPrevious` só existe uma notificação do app por vez, e a ação a remove, então hoje não há como somar duas vezes. A defesa depende desse comportamento do sistema, que precisa ser confirmado nos 66 aparelhos (alguns guardam a notificação no histórico). Se uma notificação antiga do mesmo dia continuar tocável depois de outra já usada, ela soma.
Correção (opcional, defesa extra): recusar também `s < lastSec` no mesmo dia (`s <= lastSec` em vez de `s == lastSec`). O dia já está no payload, então um relógio atrasado só atrapalha dentro do mesmo dia. Conferir no relógio real se a notificação some depois da ação.

**M4 — O log limpo em `load()` só é gravado na próxima escrita.**
`source/Store.mc:221`. `cleanLog` corrige o log na memória, mas o Storage segue com o valor corrompido até a próxima adição, exclusão ou virada do dia. Como toda leitura passa por `cleanLog`, o efeito é nulo: só registro o achado.
Correção (opcional): se `cleanLog` devolver menos itens do que o array guardado, chamar `saveLog()` dentro de um `try` em `load()`.

**M5 — Dia da pausa e fuso para trás.**
`source/Store.mc:617-619`, `source/Reminder.mc:248`. A pausa compara com igualdade. Se o fuso volta um dia (o app aceita `K_DAY = hoje + 1` como "hoje"), a pausa feita "amanhã" deixa de valer e os lembretes voltam no mesmo dia real. O caso é raro (viagem cruzando a linha de data) e não tem impacto de segurança.
Correção (opcional): aceitar `pauseDay == hoje || pauseDay == hoje + 1`, como `todayTotal` já faz.

## Recomendações para o relógio real
- Confirmar que, ao tocar em um dos dois botões, a notificação some e o outro botão não fica disponível no histórico de notificações (sustenta o M3).
- Conferir que o background com 2 botões e a leitura de `K_QUICK` cabem nos 64 KB nos aparelhos com menos memória (8,1 KB estáticos segundo o CLAUDE.md, folga ampla).
- Revisar `PRIVACY.md` e `docs/store/listing.md` nos 6 idiomas: a v1.1.0 não coleta nada novo, então o texto de privacidade continua válido; só falta incluir os 3 idiomas novos na página da loja.
