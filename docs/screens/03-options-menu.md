# 03 — Opções (Menu2 nativo) — Etapa 3

## Objetivo
Acesso à meta, às conquistas e aos ajustes a partir da tela principal.

## Menu Opções

Título: `OptionsTitle`.

| # | id | Rótulo | Sub-rótulo | Ao escolher |
|---|---|---|---|---|
| 1 | `OPT_GOAL` | `OptGoal` | meta atual: `meta + " " + unidade` (ex. "2500 ml") | abre submenu Meta |
| 2 | `OPT_ACHIEVEMENTS` | `OptAchievements` | sequência atual: `StreakDaysOne` / `StreakDaysMany` | abre 08 Conquistas |
| 3 | `OPT_SETTINGS` | `OptSettings` | — | abre 06 Ajustes |

Foco inicial: item 1. `onShow` atualiza os sub-rótulos 1 e 2 se mudaram.

## Submenu Meta (Menu2)

Título: `OptGoal`.

| # | id | Rótulo | Sub-rótulo | Ao escolher |
|---|---|---|---|---|
| 1 | `GOAL_WEIGHT` | `GoalByWeight` | peso salvo: `peso + " " + unidade de peso` (ex. "70 kg"; sem peso salvo: vazio) | abre 04 Meta por peso |
| 2 | `GOAL_MANUAL` | `GoalManual` | meta atual (ex. "2500 ml") | abre 05 Meta manual |

- Foco inicial: item 1.
- Confirmar em 04/05: `popView` volta para este submenu (nativo), que atualiza os sub-rótulos no `onShow`. BACK aqui volta para Opções, que mostra a meta nova no item 1.

## Ações (os dois menus)

| Ação | FR255 / FR255m / FR265 | vívoactive 5 / 6 | Touch |
|---|---|---|---|
| Navegar | UP / DOWN | — | swipe para cima / baixo |
| Escolher | START | botão de cima | toque no item |
| Voltar | BACK | botão de baixo | swipe para a direita |

## Strings (pior caso 260×260)

| ID | Status | Posição | Limite |
|---|---|---|---|
| `OptGoal` | nova | item do Opções **e** título do submenu | ≤ 12 ("Goal" / "Meta" / "Meta") |
| `GoalByWeight` | nova | item | ≤ 14 ("By weight" / "Por peso" / "Por peso") |
| `GoalManual` | nova | item | ≤ 14 ("Manual" / "Manual" / "Manual") |
| `OptGoalWeight` | **removida** | — | trocada por `OptGoal` + `GoalByWeight` |
| `OptGoalManual` | **removida** | — | trocada por `GoalManual` |

Reutilizadas: `OptionsTitle`, `OptAchievements`, `OptSettings`, `StreakDaysOne/Many`, `UnitMl`/`UnitOz`, `UnitKg`/`UnitLb`.


## Revisão de navegação v0.4.1 (vale sobre o resto deste arquivo)
- Submenu Meta ganha o 3º item: **Meta inteligente** (`ToggleMenuItem`, `SetSmartGoal` / `SetSmartGoalSub`), vindo de Ajustes.

## v1.1.0 (vale sobre o resto deste arquivo)

| # | id | Rótulo | Sub-rótulo | Visível | Ao escolher |
|---|---|---|---|---|---|
| 4 | `OPT_PAUSE` | `NotifPause` ("Pausar hoje") | desligado: `SetNotifications` ("Lembretes"); ligado: `NotifPauseSub` ("Até amanhã") | lembretes ligados **e** hoje é dia ativo | `ToggleMenuItem`: alterna a pausa de hoje (09, v1.1.0) |

- Último item: é um atalho de um dia, menos usado que Meta/Conquistas/Ajustes, e fica longe do foco inicial.
- Mesmo estado do toggle em Ajustes → Lembretes (uma chave, `K_PAUSE_DAY`). Desfazer a pausa = desligar aqui ou lá.
- A lista Hoje (12) **não** entra em Opções (fica no menu Adicionar).
- Navegação igual ao resto do menu (UP/DOWN/START/BACK; botão de cima/baixo; toque e swipe).
