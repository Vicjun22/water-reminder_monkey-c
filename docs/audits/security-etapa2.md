# Auditoria de segurança e privacidade — Etapa 2 (v0.2.0)

Auditor: security-jarvis · Data: 2026-12-09 · Escopo: `manifest.xml`, `source/Store.mc`, `source/Reminder.mc`, `source/ReminderService.mc`, `source/WaterReminderApp.mc`, recursos de strings, busca global por APIs de rede, sensores, propriedades e logs.
Nenhum código de produção foi alterado.

## Resumo

| Gravidade | Qtde |
|---|---|
| Crítica | 0 |
| Alta | 0 |
| Média | 1 |
| Baixa | 3 |
| Info | 5 |

A regra "atualizar nunca apaga dados do usuário" está **cumprida**: a migração v1→v2 só cria chaves ausentes ou inválidas e não toca nas chaves da Etapa 1. App 100% offline, permissões mínimas, sem logs.

## Verificações aprovadas

| Item | Resultado |
|---|---|
| Permissões (`manifest.xml:11-14`) | Só `Background` e `Notifications`, as duas necessárias para os lembretes. Sem `Communications`, `Positioning`, `Sensor`, `SensorHistory`, `UserProfile`, `FitContributor`. |
| Comunicação externa | Nenhum uso de `Communications`, `makeWebRequest`, `transmit`, `Background.exit` com dados (sai com `null`, `ReminderService.mc:26`). |
| Sensores / dados pessoais | Só `Activity.getActivityInfo().timerState` (`ReminderService.mc:58-63`), sem permissão e sem gravar nada. Peso é digitado pelo usuário, não lido do perfil. |
| Configurações do celular | Não existem (`resources/` sem `settings/` ou `properties`, nenhum `Properties`/`onSettingsChanged`). Nada a validar. |
| `System.println` | Nenhuma ocorrência em `source/`. |
| Leitura de Storage | Toda leitura passa por `Reminder.readNum`/`readBool` (`Reminder.mc:42-53`): tipo, faixa e ausência, com padrão por campo. Horários e intervalo ainda passam por `isValidTime`/`isValidInterval` (`Store.mc:127-135`, `Reminder.mc:65-75`). Teste com `K_GOAL = "x"` e janela invertida existe (`WaterLogicTest.mc:197-210`). |
| Esquema / migração | `SCHEMA_VERSION = 2` (`Store.mc:11`). `migrate()` (`Store.mc:82-101`) usa `fillNum`/`fillBool`, que só gravam quando o valor está ausente ou é inválido; `K_GOAL_ANIM_DAY` só é criado se `null`. Downgrade (esquema > 2) não é tocado. Teste v1→v2 em `WaterLogicTest.mc:157-190`. |
| "Atualizar nunca apaga" | Nenhum `clearValues`/`deleteValue` no código de produção (só em `WaterLogicTest.mc`, módulo `(:test)`, excluído do build de release). Chaves 1-11 da v1 não são regravadas na migração. |
| Background | Lê apenas 1, 2, 3, 13-19; grava apenas `K_LAST_REMIND` (`ReminderService.mc:48`). O app nunca grava 19. Exceções capturadas (`ReminderService.mc:21-24`) e `Background.exit` sempre chamado. |
| Desligar lembretes | Dupla proteção: o evento é removido (`Store.mc:318-319`) e o background ainda checa `K_NOTIF_ON` (`ReminderService.mc:30`). |

## Achados

### M1 — Data salva no futuro congela o dia (Média)
- **Arquivo:** `source/WaterLogic.mc:96-98` (`isNewDay`), usado em `source/Store.mc:141-149` e `source/ReminderService.mc:39`.
- **Problema:** `K_DAY` é aceito em `0..DAY_MAX` (`Store.mc:106`). Se for gravado um dia no futuro (relógio com data errada antes de sincronizar com GPS/celular, ou valor corrompido válido como Number), `isNewDay` retorna `false` até a data real alcançar o valor salvo. Enquanto isso o total nunca zera, o teto (= meta) fica atingido e o usuário não consegue registrar água; o background lê `K_DAY != hoje` e usa total 0, então os lembretes continuam, mas o app não deixa registrar. Com `K_DAY = 0x7FFFFFFF` isso é permanente. Vale o mesmo para `K_LAST_GOAL_DAY` no futuro: `currentStreak` (`WaterLogic.mc:87-92`) mantém a sequência viva indefinidamente.
- **Correção sugerida:** manter a tolerância de fuso para trás, mas limitar: considerar novo dia se `today > storedDay` **ou** `storedDay > today + 1` (mais de 1 dia no futuro não é fuso, é data inválida). Em `load()`, tratar `lastGoalDay > today + 1` como `-1` (só em memória; a sequência recomeça). Adicionar teste com `K_DAY = today + 400`.

### B1 — Ordem de escrita na virada do dia (Baixa)
- **Arquivo:** `source/Store.mc:146-147`.
- **Problema:** `refreshDay()` grava `K_DAY` (novo dia) antes de `K_TOTAL = 0`. Se o background rodar entre as duas escritas, lê o dia de hoje com o total de ontem e pode pular um lembrete (total ≥ meta). Não há perda de dados; é a única corrida real entre app e background, já que nenhum dos dois grava chave do outro.
- **Correção sugerida:** gravar `K_TOTAL` antes de `K_DAY`. No pior caso o background vê total 0 com o dia antigo, o que já resulta em total 0 (`ReminderService.mc:39-41`).

### B2 — Gravação de Storage sem tratamento no app (Baixa)
- **Arquivo:** `source/Store.mc:69, 75, 97, 100` (migração) e demais `setValue` em `Store.mc`.
- **Problema:** `Application.Storage.setValue` pode lançar exceção (ex.: armazenamento cheio). Em `migrate()`, chamado por `getInitialView` (`WaterReminderApp.mc:22`), isso derruba o app na abertura, todas as vezes, pois `K_SCHEMA` não chega a ser gravado. Probabilidade muito baixa (dados minúsculos), impacto alto (app não abre).
- **Correção sugerida:** envolver `migrate()` em `try/catch`; em caso de falha, seguir com `load()` (que já valida tudo e usa padrões em memória) e tentar migrar de novo na próxima abertura.

### B3 — Dia inválido zera o total válido (Baixa)
- **Arquivo:** `source/Store.mc:143-147`.
- **Problema:** se só `K_DAY` estiver corrompido (`day < 0`), `refreshDay` zera `K_TOTAL` mesmo que o total seja válido. Fere levemente "corrigir o campo inválido sem apagar os outros". Aceitável porque um total sem dia não é confiável, mas deve ser decisão registrada.
- **Correção sugerida:** registrar a decisão no CLAUDE.md, ou, se `K_DAY` inválido e `K_TOTAL` válido, assumir `day = today` sem zerar.

### I1 — Marca de lembrete gravada antes de mostrar (Info)
- **Arquivo:** `source/ReminderService.mc:48-50`.
- `K_LAST_REMIND` é gravado antes de `loadResource`/`showNotification`. Se algum deles falhar, um lembrete é perdido em silêncio e volta no próximo intervalo. Escolha segura (evita repetição); manter. Se `setValue` lançar com o app aberto (a validar no aparelho), nenhuma notificação aparece, o que também é aceitável.

### I2 — Valores corrigidos só em memória (Info)
- **Arquivo:** `source/Store.mc:103-136`.
- `load()` corrige para o padrão em memória e não regrava. O valor inválido fica no Storage até a próxima escrita daquele campo. Coerente com o background, que aplica os mesmos padrões (`Reminder.schedule`). Nenhuma ação necessária.

### I3 — Conteúdo da notificação (Info)
- **Arquivo:** `source/ReminderService.mc:49-50`, `resources*/strings/strings.xml:70`.
- O corpo mostra "total / meta ml" na notificação do relógio (visível na tela de bloqueio). É local ao relógio, sem envio ao celular pelo app. Dado de baixa sensibilidade; aceitável. `:data => 1` não é usado por nenhum handler: pode ser removido.

### I4 — Testes apagam o Storage (Info)
- **Arquivo:** `source/WaterLogicTest.mc:157, 190, 197, 210, 217, 243`.
- `clearValues()` está em módulo `(:test)` e não entra no build de release. Nunca rodar os testes (`-t`) em um relógio real com dados do usuário.

### I5 — Teto de `K_TOTAL` acima da meta (Info)
- **Arquivo:** `source/Store.mc:105`.
- `K_TOTAL` aceita até 99999 ml, acima de `GOAL_MAX` (6000). Um valor corrompido alto fica preso até a virada do dia (teto atingido). Inofensivo; opcionalmente limitar a `GOAL_MAX` na leitura.

## Pendências de validação no aparelho real
- Gravação de Storage pelo background com o app em primeiro plano (I1).
- Comportamento do evento temporal recorrente após atualização do app (o evento só é re-registrado ao abrir o app, `WaterReminderApp.mc:23`).
