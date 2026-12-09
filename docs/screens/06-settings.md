# 06 — Ajustes (Menu2 nativo + picker + Confirmation) — Etapas 2–4

## Objetivo
Ajustes locais do app: lembretes, garrafa favorita, meta inteligente, vibração, sons, zerar hoje, versão.

## Estrutura

Título: `SettingsTitle`. Ordem: o que muda o uso diário no topo; preferências de feedback no meio; ação destrutiva e versão no fim.

| # | Tipo | id | Rótulo | Sub-rótulo | Ao escolher |
|---|---|---|---|---|---|
| 1 | `MenuItem` | `SET_NOTIF` | `SetNotifications` | `NotifStateOn` / `NotifStateOff` | abre 09 Lembretes |
| 2 | `MenuItem` | `SET_BOTTLE` | `SetBottle` | `N + " " + unidade` (ex. "500 ml") | picker Garrafa |
| 3 | `ToggleMenuItem` | `SET_SMART` | `SetSmartGoal` | `SetSmartGoalSub` (fixo) | alterna e salva (Etapa 4; item só existe nessa build) |
| 4 | `ToggleMenuItem` | `SET_VIBRATION` | `SetVibration` | `SetVibrationSub` | alterna e salva |
| 5 | `ToggleMenuItem` | `SET_SOUNDS` | `SetAppSounds` | — | alterna e salva (só onde `Caps.SOUNDS`) |
| 6 | `MenuItem` | `SET_RESET` | `SetResetToday` | — | Confirmation `ConfirmResetToday` |
| 7 | `MenuItem` | `SET_VERSION` | `SetVersion` | versão crua | sem ação |

- Foco inicial: item 1. `onShow` atualiza sub-rótulos 1 e 2.
- **Zerar sequência removido** (decisão do usuário). A migração mantém sequência e melhor sequência intactas; só os textos saem.
- Meta inteligente: padrão **desligada** (não muda a meta sem o usuário saber). Ligada: após treino, soma +500 ml/h à meta do dia (arredondado a 50 ml, teto +1500 ml/dia), calculado ao abrir o app.
- Zerar hoje: também esvazia a pilha de desfazer (02).

## Picker Garrafa favorita (GoalPickerView, modo `PICK_BOTTLE`)

Layout, toque e navegação idênticos à 04. Título `BottleTitle`; linha de 81% vazia.

| Unidade | Faixa | Passo | Padrão |
|---|---|---|---|
| ml | 100–1500 | 50 | 500 |
| oz | 4–50 | 2 | valor salvo convertido e arredondado ao par mais próximo (500 ml → 16) |

Confirmar: salva em ml (11-units), `popView` para Ajustes (sub-rótulo atualizado). A favorita passa a ser o 1º item do menu Adicionar e o valor do atalho. Cancelar: volta sem salvar.

## Ações

| Ação | FR255 / FR255m / FR265 | vívoactive 5 / 6 | Touch |
|---|---|---|---|
| Navegar | UP / DOWN | — | swipe cima / baixo |
| Escolher / alternar | START | botão de cima | toque no item |
| Voltar para Opções | BACK | botão de baixo | swipe para a direita |

## Strings (pior caso 260×260)

| ID | Status | Posição | Limite |
|---|---|---|---|
| `SetBottle` | nova | item | ≤ 14 ("My bottle" / "Minha garrafa" 13 / "Mi botella") |
| `BottleTitle` | nova | título do picker, y=17% | ≤ 12 ("Bottle" / "Garrafa" / "Botella") |
| `SetSmartGoal` | nova (Etapa 4) | item | ≤ 14 ("Smart goal" / "Meta dinâmica" / "Meta dinámica") |
| `SetSmartGoalSub` | nova (Etapa 4) | sub-rótulo | ≤ 18 ("Adds after workout" / "Soma após treinos" / "Suma tras entrenar") |
| `SetResetStreak` | **removida** | — | — |
| `ConfirmResetStreak` | **removida** | — | — |

Reutilizadas: `SettingsTitle`, `SetNotifications`, `NotifStateOn/Off`, `SetVibration`, `SetVibrationSub`, `SetAppSounds`, `SetResetToday`, `ConfirmResetToday`, `SetVersion`, unidades.


## Revisão de navegação v0.4.1 (vale sobre o resto deste arquivo)
- **Meta inteligente saiu de Ajustes**: é o 3º item do submenu Meta (03): Por peso / Manual / Meta inteligente (toggle `SetSmartGoal` + `SetSmartGoalSub`, desligada por padrão). Ajustes: Lembretes, Minha garrafa, Vibração, Sons do app, Zerar hoje, Versão.
