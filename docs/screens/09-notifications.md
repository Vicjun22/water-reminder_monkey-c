# 09 — Lembretes (Menu2 nativo + submenus + picker de hora)

## Objetivo
Ligar/desligar os lembretes de beber água e escolher horário e intervalo. Também as notificações do sistema (lembrete com botão, pergunta pós-treino e, na v0.6.0, a noturna) e o que o app mostra quando é aberto por elas. **v0.6.0: ver a seção no fim do arquivo (lembrete por ritmo, "Não perturbe", noturna). v1.1.0: dias ativos, "Pausar hoje" e 2º botão nas notificações (seção final).**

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

---

## v0.6.0 — Lembrete por ritmo, "Não perturbe" e notificação noturna (vale sobre o resto deste arquivo)

### Menu Lembretes (ordem final)

| # | Tipo | id | Rótulo | Sub-rótulo | Padrão |
|---|---|---|---|---|---|
| 1 | Toggle | `NOTIF_ON` | `NotifEnabled` | — | ligado |
| 2 | **Toggle (novo)** | `NOTIF_PACE` | `NotifPace` | `NotifPaceSub` (fixo, nos dois estados) | **ligado** |
| 3 | Menu | `NOTIF_MODE` | `NotifMode` | `NotifModeStd` / `NotifModeCustom` | Padrão |
| 4–6 | Menu | Início / Fim / Intervalo | (v0.4.1) | hora / intervalo | 8:00 / 22:00 / 1 h |

- Item 2 fica logo abaixo de Ligados porque muda *quando* os lembretes saem, como o liga/desliga; horários vêm depois. Sempre visível (mesmo com lembretes desligados). Ação: alterna e salva (chave nova, ausente = ligado; migração não precisa gravar).
- `ToggleMenuItem` com sub-rótulo fixo (string única, não `{:enabled, :disabled}`): o switch já mostra o estado; o sub-rótulo explica o efeito.
- Navegação igual ao resto do menu (UP/DOWN/START/BACK; botão de cima/baixo; toque e swipe).

### Regra do lembrete por ritmo (background)
- Ligado: o lembrete **comum** só sai se `total < meta × fração`, com `fração = (agora − início) / (fim − início)` da janela de lembretes (a mesma do marcador de ritmo da 01/10). Fora da janela já não sai nada.
- Desligado: comportamento da v0.5.0 (todas as outras condições continuam).
- Não afeta a pergunta pós-treino nem a noturna (a noturna só depende de a meta não estar batida).

### "Não perturbe" e sono (automático, sem ajuste)
- Nenhum lembrete comum e nenhuma noturna enquanto o relógio estiver em "Não perturbe" ou no horário de sono. Sem item de menu e sem texto na tela: é o comportamento esperado de um app nativo.
- Disparo bloqueado **não** grava `K_LAST_REMIND` nem `K_NIGHT_DAY`: o próximo disparo tenta de novo. Se a janela noturna passar inteira em "Não perturbe", não há noturna nesse dia.
- A detecção (ex. `DeviceSettings.doNotDisturb`; horário de sono) é do especialista. Lembrete do CLAUDE.md: **nunca chamar `UserProfile.getProfile()`**; se o sono só puder vir dali, fica só o "Não perturbe" (muitos relógios o ligam sozinhos no sono).
- A pergunta pós-treino segue a mesma regra (não sai em "Não perturbe").

### C) Notificação noturna (resumo do dia)

Regras (CLAUDE.md item 6 + parecer): lembretes ligados; janela `[F − max(60, I), F]`; no máximo uma por dia; só com a meta de hoje não batida; nunca junto com outro lembrete no mesmo disparo; ignora "registrou há menos de um intervalo" e o ritmo; respeita treino e "Não perturbe" (sem marcar).

```
Variante recorde                          Variante comum
+---------------------------+            +---------------------------+
| Recorde à vista!          |  título    | Meta de hoje              |
| Faltam 750 ml para 8 dias |  corpo     | Faltam 750 ml para a meta |
|        [ +500 ml ]        |  botão     |        [ +500 ml ]        |
+---------------------------+            +---------------------------+
```

| Variante | Quando | Título | Corpo |
|---|---|---|---|
| **Recorde** | `rec = ((último dia com meta = ontem) ? sequência : 0) + 1`; `rec > melhor` **e** `rec ≥ 2` (mesma regra da animação 07, sem "recorde" no 1º dia de uso) | `NightRecordTitle` | `NightRecordBody`: `$1$` = falta, `$2$` = `StreakDaysMany` com `rec` |
| **Comum** | todos os outros casos | `NightTitle` | `NightBody`: `$1$` = falta |

- Falta = `meta − total` na unidade efetiva (11-units): `N + " " + UnitMl` ou oz **arredondado para cima** (nunca diz que falta menos do que falta). Ex.: "750 ml", "26 oz".
- Botão: o mesmo do lembrete ("+" garrafa + unidade); `:data` = `{dia, hora do disparo, tipo = noturna}`; ao abrir, mesmo tratamento da tabela "O que o app mostra ao abrir".
- Tocar no corpo abre a principal normal.

### Strings v0.6.0 deste arquivo
Limites de notificação: título ≤ 20 (1 linha no sistema), corpo ≤ 28 (o sistema quebra o corpo em 2 linhas; o antigo ≤ 20 era para caber em 1). **Validar no relógio real** (fr255 é o pior caso).

| ID | Status | Posição | Limite | Escopo | Sugestão EN / PT / ES |
|---|---|---|---|---|---|
| `NotifPace` | **nova** | menu Lembretes, item 2 | ≤ 14 | app | "Pace mode" / "Por ritmo" / "Por ritmo" |
| `NotifPaceSub` | **nova** | sub-rótulo do item 2 | ≤ 18 | app | "Only if behind" / "Só se atrasado" / "Solo si vas atrás" |
| `NightRecordTitle` | **nova** | noturna recorde, título | ≤ 20 | **background** | "Record in sight!" / "Recorde à vista!" / "¡Récord a la vista!" |
| `NightRecordBody` | **nova** | noturna recorde, corpo; `$1$` = "750 ml", `$2$` = "8 dias" | ≤ 28 com "6000 ml" e "365 dias" | **background** | "$1$ left for $2$" / "Faltam $1$ para $2$" / "Faltan $1$ para $2$" |
| `NightTitle` | **nova** | noturna comum, título | ≤ 20 | **background** | "Today's goal" / "Meta de hoje" / "Meta de hoy" |
| `NightBody` | **nova** | noturna comum, corpo; `$1$` = "750 ml" | ≤ 28 com "6000 ml" | **background** | "$1$ left to your goal" / "Faltam $1$ para a meta" / "Faltan $1$ para la meta" |
| `StreakDaysMany` | alterada (escopo) | `$2$` do corpo recorde | ≤ 12 | passa a ter `scope="background"` | — |

Reutilizadas no background: `UnitMl`, `UnitOz` (já com escopo).

---

## v1.1.0 — Dias ativos, "Pausar hoje" e botão "+ copo pequeno" (vale sobre o resto deste arquivo)

### Menu Lembretes (ordem final)

| # | Tipo | id | Rótulo | Sub-rótulo | Padrão |
|---|---|---|---|---|---|
| 1 | Toggle | `NOTIF_ON` | `NotifEnabled` | — | ligado |
| 2 | **Toggle (novo)** | `NOTIF_PAUSE` | `NotifPause` | ligado: `NotifPauseSub` ("Até amanhã"); desligado: nenhum | desligado |
| 3 | Toggle | `NOTIF_PACE` | `NotifPace` | `NotifPaceSub` | ligado |
| 4 | Menu | `NOTIF_MODE` | `NotifMode` | `NotifModeStd` / `NotifModeCustom` | Padrão |
| 5–7 | Menu | Início / Fim / Intervalo | (v0.4.1) | hora / intervalo | 8:00 / 22:00 / 1 h |
| 8 | **Menu (novo)** | `NOTIF_DAYS` | `NotifDays` | resumo dos dias (abaixo) | todos |

- "Pausar hoje" fica logo abaixo de Ligados: é a ação do dia a dia (doença, viagem, dia de descanso), junto do liga/desliga.
- "Dias ativos" fica no fim, junto dos horários. **Não** muda o modo para Personalizado (vale nos dois modos; a regra da v0.4.1 é só para Início/Fim/Intervalo).
- Todos os itens sempre visíveis, mesmo com lembretes desligados (regra da v0.4.1).

### Pausar lembretes hoje
- `ToggleMenuItem`; ligar grava `K_PAUSE_DAY` = hoje; desligar apaga (ou grava -1). Vale **só hoje**: à meia-noite a pausa termina sozinha (`K_PAUSE_DAY` ≠ hoje), sem gravação.
- Efeito (parecer): passo 1b da ordem de decisão do background → nada e sem gravar. Vale para o lembrete comum, a **noturna** e a **pergunta pós-treino**.
- **Como desfazer**: desligar o mesmo toggle (aqui ou em Opções, 03). Recomendação: ao **ligar** "Ligados" (de desligado para ligado), apagar a pausa de hoje: quem religa os lembretes quer recebê-los.
- **Também em Opções** (03, último item), porque o caminho Opções → Ajustes → Lembretes → Pausar tem 4 níveis para uma ação de um dia. Em Opções o mesmo toggle aparece só com lembretes ligados **e** hoje sendo dia ativo (fora disso não há o que pausar). Sub-rótulo em Opções: desligado `SetNotifications` ("Lembretes", explica o que se pausa); ligado `NotifPauseSub`.
- Onde a pausa aparece: sub-rótulo do item Lembretes em Ajustes passa a `NotifStatePaused` ("Pausados hoje") quando ligado + pausado; glance "Pausado hoje" (10). A principal não muda (sem ícone; o glance e os menus bastam).
- Sem vibração nem confirmação: é reversível com o mesmo toque.

### Dias ativos
Submenu Menu2, título `NotifDays`, 7 `CheckboxMenuItem` (aqui é escolha múltipla, ao contrário de Unidades).

```
   .-~ Dias ativos ~-.
  |> [x] Domingo     |       ordem a partir do 1º dia da semana do relógio
  |  [x] Segunda     |
  |  [x] Terça       |
  |  ...             |
  |  [ ] Sábado      |
   '-.____________.-'
```

- **Nomes dos dias do sistema**, sem strings novas: `Gregorian.info(momento, Time.FORMAT_LONG).day_of_week` para 7 momentos consecutivos (já vem no idioma do relógio, inclusive DE/FR/IT). Se o especialista constatar nome longo demais em algum idioma (> 14 no 218), usar `FORMAT_MEDIUM` ("Seg", "Mon"). Se algum aparelho devolver em inglês fora do idioma, plano B: 7 strings `Day1…Day7` (custo pequeno).
- Ordem: a partir de `System.getDeviceSettings().firstDayOfWeek` quando existir (`has`), senão domingo — a mesma regra do calendário da 08.
- Máscara `K_NOTIF_DAYS` = 42, 7 bits (bit 0 = domingo … bit 6 = sábado, independente da ordem exibida); ausente = todos. Grava **a cada mudança** (padrão nativo de ajustes), não ao sair.
- **Nunca vazio**: desmarcar o último dia marcado é recusado — o delegate remarca o item (`setChecked(true)`), redesenha e mostra o toast `NotifDaysMin` se `WatchUi has :showToast`; sem toast, a marca simplesmente não sai. (Se a máscara vier 0 do Storage por dado inválido, o parecer manda tratar como lembretes desligados; a interface nunca grava 0.)
- Foco inicial: o 1º dia da lista. BACK volta ao menu Lembretes, que atualiza o sub-rótulo.

Sub-rótulo do item 8:

| Máscara | Texto |
|---|---|
| 7 dias | `DaysAll` ("Todos os dias") |
| seg–sex | `DaysWeekdays` ("Dias úteis") |
| sáb + dom | `DaysWeekend` ("Fim de semana") |
| outras | `StreakDaysOne` / `StreakDaysMany` com a contagem ("1 dia", "4 dias") |

Efeito no background: dia inativo = passo 1b (nada, sem gravar) para comum, noturna e pós-treino. Glance: "Próximo: <dia> 8:00" (10).

### Navegação (menus desta seção)

| Ação | 5 teclas (FR255/255s/265, fēnix…) | E + B / E + M + B (vívoactive, Venu, Approach) | Touch |
|---|---|---|---|
| Navegar | UP / DOWN | — | swipe cima / baixo |
| Alternar pausa / marcar dia | START | botão de cima | toque no item |
| Voltar | BACK | botão de baixo | swipe para a direita |

### Notificações: 2º botão "+ copo pequeno"
Vale para as três: lembrete (A), pós-treino (B) e noturna (C).

```
+---------------------------+
| Hora de beber água        |
| 1250 / 2500 ml            |
|   [ +500 ml ] [ +200 ml ] |   1º = garrafa favorita; 2º = copo pequeno
+---------------------------+
```

- **1º botão**: garrafa favorita (como hoje). **2º botão**: a 1ª quantidade rápida (13) diferente da favorita, em ordem crescente (normalmente a menor). Rótulo por concatenação `"+" + N + " " + unidade` (≤ 10, sem string nova).
- Sem 2º botão se não houver quantidade diferente da favorita.
- A ordem e o desenho dos botões são do sistema (lista ou lado a lado). FR255/255s e Instinct AMOLED: UP/DOWN + START; com toque: toque no botão.
- Cada botão leva no `:data` o **volume em ml** além de `{dia, hora, tipo}`: o app soma o que o botão prometia, mesmo que o usuário mude a favorita ou as quantidades antes de tocar. Idempotência: o id processado (`K_LAST_ACTION`) é o mesmo para os dois botões de uma notificação (tocar os dois soma só o primeiro).
- Ao abrir: mesmo fluxo da tabela "O que o app mostra ao abrir" (soma, aviso com `UndoHintMenu`, animação se cruzar a meta). O registro entra na lista Hoje (12) com a hora em que o app processou a ação.
- "Adiar" não entra (parecer: o background não recebe ações; "Mais tarde" = dispensar já adia um intervalo).

### Strings v1.1.0 deste arquivo (pior caso 218×218)

| ID | Status | Posição | Limite | Escopo | Sugestão EN / PT / ES |
|---|---|---|---|---|---|
| `NotifPause` | **nova** | item 2 de Lembretes; item de Opções | ≤ 14 | app | "Pause today" / "Pausar hoje" / "Pausar hoy" |
| `NotifPauseSub` | **nova** | sub-rótulo com a pausa ligada | ≤ 18 | app | "Until tomorrow" / "Até amanhã" / "Hasta mañana" |
| `NotifStatePaused` | **nova** | sub-rótulo de Lembretes em Ajustes | ≤ 18 | app | "Paused today" / "Pausados hoje" / "Pausadas hoy" |
| `NotifDays` | **nova** | item 8 e título do submenu | ≤ 12 | app | "Active days" / "Dias ativos" / "Días activos" |
| `DaysAll` | **nova** | sub-rótulo | ≤ 18 | app | "Every day" / "Todos os dias" / "Todos los días" |
| `DaysWeekdays` | **nova** | sub-rótulo | ≤ 18 | app | "Weekdays" / "Dias úteis" / "Días laborables" |
| `DaysWeekend` | **nova** | sub-rótulo | ≤ 18 | app | "Weekends" / "Fim de semana" / "Fin de semana" |
| `NotifDaysMin` | **nova** | toast ao tentar desmarcar o último dia | ≤ 18 | app | "At least 1 day" / "Mínimo de 1 dia" / "Mínimo 1 día" |

Reutilizadas: `SetNotifications` (sub-rótulo em Opções), `StreakDaysOne`/`StreakDaysMany` (contagem de dias), `UnitMl`/`UnitOz` (botões).

## v1.3.0 — No pulso (vale sobre o resto deste arquivo)

Objetivo: ajuste opcional "só lembrar com o relógio no pulso". Parecer técnico: `docs/offwrist-1.3.0.md` (sinais, riscos, ordem de decisão). Decisões do comandante: `ToggleMenuItem`, **desligado por padrão**.

### Menu Lembretes (ordem final)

| # | Tipo | id | Rótulo | Sub-rótulo | Padrão |
|---|---|---|---|---|---|
| 1 | Toggle | `NOTIF_ON` | `NotifEnabled` | — | ligado |
| 2 | Toggle | `NOTIF_PAUSE` | `NotifPause` | (v1.1.0) | desligado; só com lembretes ligados |
| 3 | Toggle | `NOTIF_PACE` | `NotifPace` | `NotifPaceSub` | ligado |
| 4 | **Toggle (novo)** | `NOTIF_WRIST` | `NotifWrist` | `NotifWristSub` ou `NotifNoHr` (abaixo) | **desligado** |
| 5 | Menu | `NOTIF_MODE` | `NotifMode` | Padrão / Personalizado | Padrão |
| 6–8 | Menu | Início / Fim / Intervalo | (v0.4.1) | hora / intervalo | 8:00 / 22:00 / 1 h |
| 9 | Menu | `NOTIF_DAYS` | `NotifDays` | resumo dos dias | todos |

```
   .-~ Lembretes ~-.
  |  Ligados    [on] |
  |  Por ritmo  [on] |
  |> Só no pulso[  ] |      sub-rótulo: "Usa a FC do pulso"
  |  Modo            |
   '-.____________.-'
```

- **Logo após Ritmo**: os dois são filtros de "quando lembrar"; ficam juntos, antes dos horários.
- **Sempre visível**, mesmo com lembretes desligados (regra da v0.4.1, como Ritmo e os horários). "Pausar hoje" é a única exceção porque é uma ação do dia, não um ajuste. Assim a reconstrução da lista (`build()`) não muda por causa deste item; `_count` passa a 8 / 9.
- Grava a cada mudança (padrão nativo). Chave nova sugerida: `K_WRIST` = 47 (ausente = desligado). O programador confirma o número.
- Efeito (parecer, seção 5): passo 3 da ordem de decisão, junto com DND/sono → nada e sem gravar. Vale para o lembrete comum e a **noturna**; **não** vale para a pergunta pós-treino.

### Sub-rótulo e aviso "Sem FC do pulso"

Detecção no app (mesma regra do parecer, seção 3): **sem FC do pulso** = `currentHeartRate == null` **e** nenhuma amostra válida de `ActivityMonitor.getHeartRateHistory` nas últimas 2 h. API ausente ou exceção = "tem FC" (falha aberta: nunca acusa à toa). Calculada só em `build()`/`onShow()` e no momento de ligar o toggle; sem timer.

| Estado do ajuste | FC detectada | Sub-rótulo do item 4 | Toast |
|---|---|---|---|
| desligado | qualquer | `NotifWristSub` ("Usa a FC do pulso") | — |
| ligado | sim | `NotifWristSub` | — |
| ligado | **não** | `NotifNoHr` ("Sem FC do pulso") | — |
| ao **ligar** (desligado → ligado) | **não** | `NotifNoHr` | `NotifNoHr`, se `WatchUi has :showToast` |

- **Sub-rótulo é o aviso permanente**: cada vez que o usuário abre Lembretes com o ajuste ligado e sem FC, o item mostra "Sem FC do pulso" no lugar da explicação. Não há toast ao abrir o menu (seria repetitivo a cada visita).
- **Toast só no momento de ligar**, para a causa e o efeito ficarem juntos. Sem `showToast`, o sub-rótulo basta.
- **O toggle fica ligado** mesmo sem FC: é escolha explícita do usuário, e a falta de amostra pode ser momentânea (sensor ainda lendo ao abrir, relógio recém-colocado). Toggle nativo que desliga sozinho parece defeito. O sub-rótulo explica por que os lembretes podem não vir.
- Sem vibração nem confirmação (reversível com o mesmo toque).
- Sub-rótulo de Lembretes em Ajustes **não** muda (continua ligado / desligado / pausado): o aviso fica onde está o ajuste.

### Navegação
Igual à tabela v1.1.0 acima: UP/DOWN ou swipe navegam; START / botão de cima / toque alternam; BACK / botão de baixo / swipe para a direita voltam. FR255 e FR255 Music: tudo pelos botões. vívoactive 6 (sem MENU): o caminho é Opções → Ajustes → Lembretes, sem depender de `onMenu`.

### Variações por aparelho
Nenhuma: os 65 ids têm FC no pulso (parecer, seção 1), então o item aparece em todos, sem `Caps`. Fonte e layout são do Menu2 nativo. Em MIP e AMOLED o toast e o sub-rótulo são do sistema.

### Strings v1.3.0 deste arquivo (pior caso 218×218)

| ID | Status | Posição | Limite | Escopo | Sugestão EN / PT / ES |
|---|---|---|---|---|---|
| `NotifWrist` | **nova** | item 4 de Lembretes | ≤ 14 | app | "On wrist only" (13) / "Só no pulso" (11) / "Solo en muñeca" (14) |
| `NotifWristSub` | **nova** | sub-rótulo do item 4 | ≤ 18 | app | "Uses wrist HR" (13) / "Usa a FC do pulso" (17) / "Usa FC de muñeca" (16) |
| `NotifNoHr` | **nova** | sub-rótulo de aviso e toast ao ligar | ≤ 18 | app | "No wrist HR" (11) / "Sem FC do pulso" (15) / "Sin FC de muñeca" (16) |

- "FC" / "HR" seguem o vocabulário do próprio relógio ("FC no pulso", "Wrist Heart Rate"), que o usuário encontra em Configurações → Sensores.
- DE/FR/IT: a Localização define dentro dos mesmos limites (sugestão de termo: o nome que o relógio usa para a FC no pulso naquele idioma).
- Nenhuma string com `scope="background"`: o background não mostra nada novo.
