# 09 — Lembretes (Menu2 nativo + submenus + picker de hora)

## Objetivo
Ligar/desligar os lembretes de beber água e escolher horário e intervalo. Também as notificações do sistema (lembrete com botão e pergunta pós-treino) e o que o app mostra quando é aberto por elas.

## Menu principal (Menu2)

- Título: `NotifTitle` (≤ 12). Aberto por Ajustes → item 1.

| # | Tipo | id | Rótulo | Sub-rótulo | Visível quando | Ao escolher |
|---|---|---|---|---|---|---|
| 1 | Toggle | `NOTIF_ON` | `NotifEnabled` | — (switch nativo) | sempre | alterna e salva |
| 2 | Toggle | `NOTIF_SOUND` | `NotifSound` | — | aparelho suporta som (checagem de capacidade a definir pelo especialista, ex. `Attention has :playTone`) | alterna e salva |
| 3 | Menu | `NOTIF_MODE` | `NotifMode` | `NotifModeStd` ou `NotifModeCustom` | sempre | abre submenu Modo |
| 4 | Menu | `NOTIF_START` | `NotifStart` | hora (formato abaixo) | Modo = Personalizado | picker de hora |
| 5 | Menu | `NOTIF_END` | `NotifEnd` | hora | Modo = Personalizado | picker de hora |
| 6 | Menu | `NOTIF_INTERVAL` | `NotifInterval` | intervalo | Modo = Personalizado | submenu Intervalo |

- Itens 2–6 ficam visíveis mesmo com lembretes desligados (ajustar antes de ligar; nativo Garmin faz igual).
- Itens 4–6 aparecem/somem ao trocar o modo: no `onShow` do menu, `addItem`/`deleteItem` conforme o modo (foco fica em Modo).
- Padrões: Ligados = **sim**; Som = não; Modo = Padrão; Personalizado começa com 8:00, 22:00, 60 min.

## Submenu Modo (Menu2, 2 itens, foco no atual)

| Rótulo | Sub-rótulo |
|---|---|
| `NotifModeStd` | `"8:00-22:00, " + intervalo(60)` → ex. "8:00-22:00, 1 h" (12 h: "8AM-10PM, 1 h") |
| `NotifModeCustom` | valores personalizados atuais no mesmo formato |

Escolher salva o modo e volta (`popView`). BACK volta sem mudar.

## Picker de hora (GoalPickerView, modo `PICK_TIME`)

Mesmo layout da 04. Título = `NotifStart` ou `NotifEnd`. Valor em minutos desde 0:00, **passo 30 min**, sem volta circular.
- Início: 0:00 até (Fim − 30 min). Fim: (Início + 30 min) até 23:30. Janela sempre no mesmo dia (sem atravessar meia-noite); a seta fica TRACK no limite e explica o bloqueio.
- Exibição 24 h: "8:00" / "22:30" no número, sem unidade. 12 h (`DeviceSettings.is24Hour = false`): "8:00" / "10:30" + unidade `TimeAm`/`TimePm` no lugar de `UnitKg` (SMALL, TEXT_2).
- Linha de 81%: vazia.
- Fonte do número: NUMBER_HOT precisa do glifo ":" — **validar** com o especialista; se faltar, usar NUMBER_MEDIUM ou FONT_LARGE.
- Confirmar/cancelar e zonas de toque iguais à 04.

## Submenu Intervalo (Menu2, foco no atual)

Itens: **30 min, 45 min, 1 h, 1 h 30, 2 h, 3 h** (id = minutos). Lista fixa porque os passos não são uniformes e 6 itens cabem melhor num menu que num picker. Formatação: `< 60` → `N + " " + UnitMin`; múltiplo de 60 → `N/60 + " " + UnitHour`; senão `h + " " + UnitHour + " " + min` (ex. "1 h 30"). Escolher salva e volta.

## Formatos de sub-rótulo (todos ≤ 18)
- Hora 24 h: "H:MM"; 12 h: "H:MM" + `TimeAm/TimePm` ("10:30 PM", 8). Faixa no submenu Modo em 12 h sem minutos quando forem :00 ("8AM-10PM, 1 h 30" = 16).
- Sem string de formato: montagem por concatenação; separadores "-" e "," são ASCII (presentes em todas as fontes).

## Ações (todos os menus desta tela)

| Ação | FR255 / FR255m / FR265 | vívoactive 5 / 6 | Touch |
|---|---|---|---|
| Navegar | UP / DOWN | — | swipe cima / baixo |
| Escolher / alternar | START/ENTER | botão de cima | toque no item |
| Voltar | BACK | botão de baixo | swipe para a direita |

Ao voltar para Ajustes, o sub-rótulo do item Lembretes reflete Ligados/Desligados.

## Variações por aparelho
- Item Som some onde não há suporte (provavelmente fr255/fr255m e vívoactive — confirmar com o especialista).
- Picker de hora: fr255/fr255m só botões; vívoactive só toque/swipe para ajustar.

## Notificações do sistema (Etapas 3–4)

Ambas via `Notifications.showNotification` no background; visual, vibração e som são do sistema. Texto em título + `:body` (`subTitle` não aparece). Um único botão de ação; "Mais tarde" = fechar a notificação pelo próprio sistema (o próximo lembrete vem no intervalo).

### A) Lembrete (Etapa 3)

```
+---------------------------+
| Hora de beber água        |   título  ReminderTitle
| 1250 / 2500 ml            |   corpo   ReminderBody
|        [ +500 ml ]        |   botão   "+" + garrafa + " " + unidade
+---------------------------+
```

- Condições de envio: as da Etapa 2 (janela, meta não batida, último registro, sem treino).
- Botão: rótulo montado por concatenação (`"+" + favorita + " " + UnitMl/UnitOz`), em vez de "+ garrafa": diz exatamente o que vai entrar e não precisa de string nova. `:data` = `{dia, hora do lembrete, tipo}` (idempotência).

### B) Pergunta pós-treino (Etapa 4)

```
+---------------------------+
| Bebeu no treino?          |   título  PostWorkoutTitle
| 1250 / 2500 ml            |   corpo   ReminderBody
|        [ +500 ml ]        |   botão   igual ao A
+---------------------------+
```

- Disparo: `registerForActivityCompletedEvent` no background. Envia se Lembretes ligados e o treino durou ≥ 10 min; **ignora** janela de horário, meta batida e último registro (a pergunta é sobre registrar o que foi bebido, não sobre lembrar). Nunca durante um treino (o evento é do fim).
- `:data` = `{dia, hora de fim do treino, tipo}`.

### O que o app mostra ao abrir

| Origem | Resultado |
|---|---|
| Botão de ação, `:data` de **hoje** e ainda não processado | soma a garrafa favorita, grava o id processado (`K_LAST_ACTION`), abre a principal com o aviso "+N ml · BACK desfaz" (01); se cruzou a meta, animação (07) e depois o aviso |
| Botão de ação já processado (repetição) ou de **outro dia** (tocado depois da meia-noite) | abre a principal normal, sem somar, sem aviso |
| Toque no corpo da notificação / pop-up de abrir o app | principal normal |

- O aviso de desfazer é o mesmo de qualquer adição, então um registro por engano pela notificação se desfaz com BACK nos 2 s ou pelo item Desfazer (02).
- Meta inteligente (Etapa 4) é aplicada no mesmo `onStart`, antes de desenhar: a principal já abre com a meta atualizada.

### Variações por aparelho
Layout da notificação é do sistema. fr255/fr255m: botão escolhido por UP/DOWN + START; vívoactive/fr265: toque no botão ou botões físicos. Validar no relógio real se o botão aparece nos 5 (parecer técnico).

## Strings das notificações (Etapas 3–4; todas com `scope="background"`)

Limites conservadores (texto do sistema, sem medida no simulador ainda): título ≤ 20, corpo ≤ 20, rótulo de botão ≤ 10.

| ID | Status | Posição | Limite |
|---|---|---|---|
| `PostWorkoutTitle` | nova | título | ≤ 20 ("Drink in workout?" / "Bebeu no treino?" / "¿Bebiste entrenando?") |
| `ReminderBody` | alterada | corpo | "$1$ / $2$ $3$" com `$3$` = unidade (era "ml" fixo); ≤ 20 com "99999 / 6000 ml" (15) |
| `UnitMl`, `UnitOz` | alteradas (escopo) | corpo e botão | precisam de `scope="background"` |
| botão "+N unidade" | sem string | botão | ≤ 10 ("+1500 ml" = 8) |

Reutilizada: `ReminderTitle`.

## Strings do menu de lembretes (Etapa 2)

| ID | Posição | Limite | Sugestão EN / PT / ES |
|---|---|---|---|
| `NotifTitle` | título Menu2 | ≤ 12 | "Reminders" / "Lembretes" / "Avisos" (ES "Recordatorios" tem 13) |
| `NotifEnabled` | item (toggle) | ≤ 14 | "Enabled" / "Ativados" / "Activados" |
| `NotifSound` | item (toggle) | ≤ 14 | "Sound" / "Som" / "Sonido" |
| `NotifMode` | item | ≤ 14 | "Schedule" / "Horário" / "Horario" |
| `NotifModeStd` | sub-rótulo e item | ≤ 14 | "Default" / "Padrão" / "Predeterminado" (14) |
| `NotifModeCustom` | sub-rótulo e item | ≤ 14 | "Custom" / "Personalizado" / "Personalizado" |
| `NotifStart` | item e título do picker | ≤ 12 | "Start" / "Início" / "Inicio" |
| `NotifEnd` | item e título do picker | ≤ 12 | "End" / "Fim" / "Fin" |
| `NotifInterval` | item | ≤ 14 | "Interval" / "Intervalo" / "Intervalo" |
| `UnitMin` | sub-rótulo/item | ≤ 3 | "min" |
| `UnitHour` | sub-rótulo/item | ≤ 2 | "h" |
| `TimeAm` / `TimePm` | unidade do picker, sub-rótulos | ≤ 2 | "AM" / "PM" (iguais nos 3) |

Se `NotifModeCustom` coincidir com `AddCustom` em todos os idiomas, a Localização pode unificar.

## Decisão do comandante (após parecer do especialista)
- **Item Som removido.** O som e a vibração do lembrete seguem a configuração de alertas do relógio; o app não os controla. Ignore as linhas sobre `NOTIF_SOUND`/`NotifSound` acima. Itens renumeram (Ligados, Modo, Início, Fim, Intervalo).
- **Tela do lembrete:** notificação do sistema via `Notifications.showNotification` no background. Título curto (ex.: "Hora de beber água") + `:body` com o progresso (ex.: "1250 / 2500 ml"); `subTitle` não aparece nestes aparelhos. Tocar/abrir leva ao app. Strings com `scope="background"`.


## Revisão de navegação v0.4.1 (vale sobre o resto deste arquivo)
- Início, Fim e Intervalo ficam **sempre visíveis**, com os valores em vigor (no modo Padrão: 8:00, 22:00, 1 h). Editar qualquer um muda o modo para Personalizado automaticamente (partindo dos valores mostrados). Confirmar o picker sem mudar o valor não muda o modo.
