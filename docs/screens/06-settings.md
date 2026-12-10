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

## Unidades — v0.5.0 (vale sobre o resto deste arquivo)

### Lista de Ajustes

| # | Tipo | id | Rótulo | Sub-rótulo | Ao escolher |
|---|---|---|---|---|---|
| 1 | `MenuItem` | `SET_NOTIF` | `SetNotifications` | `NotifStateOn` / `NotifStateOff` | abre 09 Lembretes |
| 2 | `MenuItem` | `SET_BOTTLE` | `SetBottle` | volume na unidade efetiva ("500 ml" / "17 oz") | picker Garrafa |
| 3 | `MenuItem` | `SET_UNITS` | `SetUnits` | escolha atual: `UnitsAuto` / `UnitsMetric` / `UnitsImperial` | abre o menu Unidades |
| 4 | `ToggleMenuItem` | `SET_VIBRATION` | `SetVibration` | `SetVibrationSub` | alterna e salva |
| 5 | `ToggleMenuItem` | `SET_SOUNDS` | `SetAppSounds` | — | só onde `Caps.SOUNDS` |
| 6 | `MenuItem` | `SET_RESET` | `SetResetToday` | — | Confirmation `ConfirmResetToday` |
| 7 | `MenuItem` | `SET_VERSION` | `SetVersion` | versão | sem ação |

- Posição 3, logo abaixo de Minha garrafa: é uma preferência de exibição que muda o valor mostrado no item 2 (vista junto), e fica antes das preferências de feedback, como pede a ordem da lista.
- `onShow` de Ajustes atualiza os sub-rótulos dos itens 1, **2 e 3** (ao voltar de Unidades, a garrafa já aparece na nova unidade). Os índices mudam: o item 2 continua no índice 1; Unidades fica no índice 2.

### Menu Unidades (Menu2 nativo, escolha única)

Título `UnitsTitle`.

| # | Tipo | id | Rótulo | Sub-rótulo |
|---|---|---|---|---|
| 1 | `MenuItem` | `UNITS_AUTO` (0) | `UnitsAuto` | o que o relógio usa hoje: `UnitsMetricSub` ou `UnitsImperialSub` (de `weightUnits`) |
| 2 | `MenuItem` | `UNITS_METRIC` (1) | `UnitsMetric` | `UnitsMetricSub` ("ml, kg") |
| 3 | `MenuItem` | `UNITS_IMPERIAL` (2) | `UnitsImperial` | `UnitsImperialSub` ("oz, lb") |

- Padrão nativo de lista de escolha única do Garmin: o menu abre **com o foco na opção atual**; escolher grava e volta para Ajustes (`popView`), onde o sub-rótulo do item 3 mostra a nova escolha. Sem `CheckboxMenuItem` (semântica de múltipla escolha) e sem ícone de marcação (memória).
- O sub-rótulo de Automático mostra a unidade que ele vai usar, então o usuário vê o efeito antes de escolher, sem string nova.
- Escolher a opção já atual: só volta (nada gravado).
- Ao gravar: chave nova (sugestão `K_UNITS = 30` em `Reminder`, lida pelo app, glance e background; ausente ou inválida = 0 Automático, então não precisa migração e o comportamento da 0.4.2 se mantém). Recarregar `Units.init()` na hora. Nenhum valor salvo é convertido (ver 11).
- Telas abertas por baixo (principal) pegam a unidade nova no `onShow`.

### Navegação

| Ação | FR255 / FR255m / FR265 | vívoactive 5 / 6 | Touch |
|---|---|---|---|
| Abrir Unidades | START no item | botão de cima | toque no item |
| Navegar entre as 3 opções | UP / DOWN | — | swipe cima / baixo |
| Escolher (grava e volta) | START | botão de cima | toque na opção |
| Voltar sem mudar | BACK | botão de baixo | swipe para a direita |

### Strings novas (pior caso 260×260)

| ID | Posição | Limite | Sugestão EN / PT / ES |
|---|---|---|---|
| `SetUnits` | Ajustes, rótulo do item 3 | ≤ 14 | "Units" / "Unidades" / "Unidades" |
| `UnitsTitle` | título do menu Unidades | ≤ 12 | "Units" / "Unidades" / "Unidades" |
| `UnitsAuto` | item 1; também sub-rótulo do item 3 de Ajustes | ≤ 14 | "Automatic" / "Automático" / "Automático" |
| `UnitsMetric` | item 2; também sub-rótulo | ≤ 14 | "Metric" / "Métrico" / "Métrico" |
| `UnitsImperial` | item 3; também sub-rótulo | ≤ 14 | "Imperial" / "Imperial" / "Imperial" |
| `UnitsMetricSub` | sub-rótulo dos itens 1 e 2 | ≤ 18 | "ml, kg" nos 3 |
| `UnitsImperialSub` | sub-rótulo dos itens 1 e 3 | ≤ 18 | "oz, lb" nos 3 |

Nenhuma dessas strings vai para o background nem para o glance (sem `scope`).

---

## v1.1.0 (vale sobre o resto deste arquivo)

| # | Tipo | id | Rótulo | Sub-rótulo | Ao escolher |
|---|---|---|---|---|---|
| 1 | `MenuItem` | `SET_NOTIF` | `SetNotifications` | `NotifStateOn` / `NotifStateOff` / **`NotifStatePaused`** (ligados e pausados hoje) | abre 09 Lembretes |
| 2 | `MenuItem` | `SET_BOTTLE` | `SetBottle` | volume | picker Garrafa |
| 3 | **`MenuItem` (novo)** | `SET_QUICK` | `SetQuick` | `NotifModeStd` / `NotifModeCustom` | abre 13 Quantidades |
| 4 | `MenuItem` | `SET_UNITS` | `SetUnits` | escolha atual | menu Unidades |
| 5 | Toggle | `SET_VIBRATION` | `SetVibration` | `SetVibrationSub` | alterna |
| 6 | Toggle | `SET_SOUNDS` | `SetAppSounds` | — | só onde `Caps.SOUNDS` (Forerunner) |
| 7 | `MenuItem` | `SET_RESET` | `SetResetToday` | — | Confirmation; também esvazia a lista Hoje (12) |
| 8 | `MenuItem` | `SET_VERSION` | `SetVersion` | versão | sem ação |

- Quantidades logo abaixo de Minha garrafa (mesmo assunto). `onShow` atualiza os sub-rótulos 1–4.
- Picker Garrafa, Unidades e navegação sem mudança. Nenhuma string nova além das da 09 e da 13.

---

## v1.2.0 (vale sobre o resto deste arquivo)

O item 6 deixa de ser o toggle "Sons do app" (`SetAppSounds`, removida dos 6 idiomas): passa a ser `MenuItem` `SET_SOUNDS` com rótulo `SetSounds` e sub-rótulo de resumo, que abre o submenu Sons. Existe em todos os aparelhos com `Caps.SOUNDS` (todos menos vívoactive 5/6). Detalhes, prioridade do sub-rótulo, submenu e menus de escolha: **spec 14-sounds**. `onShow` também atualiza o sub-rótulo de Sons (item achado por id).
