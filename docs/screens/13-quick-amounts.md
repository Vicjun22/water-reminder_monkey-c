# 13 — Quantidades rápidas (Ajustes → Quantidades) — v1.1.0

## Objetivo
O usuário escolhe no relógio as até 6 quantidades que aparecem no menu Adicionar (02), além da garrafa favorita (que continua em Ajustes → Minha garrafa). A 1ª quantidade também é o "copo pequeno" do 2º botão das notificações (09).

## Dados (parecer do especialista)
- `K_QUICK` = 40: array de 1 a 6 valores em **ml**. Ausente = lista padrão da unidade efetiva. Só é gravada quando o usuário edita, adiciona, remove (restaurar o padrão **apaga** a chave).
- Sempre guardada e mostrada em **ordem crescente**, sem repetidos. A 1ª é a menor.
- Faixa e passo de cada valor: ml **50–1500, passo 50**; oz **2–50, passo 2** (mesma faixa de cima da garrafa favorita, mesmo piso do Personalizado).
- Trocar a unidade nunca converte nada: lista personalizada em ml é mostrada em oz arredondado (`round(ml / 29,5735)`); valores que coincidirem ao arredondar aparecem uma vez só no menu Adicionar. Lista padrão (chave ausente) segue a unidade efetiva.

### Lista padrão — decisão para o comandante
Hoje o menu tem 7 valores ml (100, 150, 200, 250, 300, 500, 750); o limite novo é 6.

| Opção | ml | oz | Copo pequeno |
|---|---|---|---|
| **A (recomendada)** | 200, 250, 300, 500, 750, 1000 | 8, 12, 16, 20, 24, 32 | 200 ml / 8 oz |
| B (mudança mínima) | 150, 200, 250, 300, 500, 750 | 8, 12, 16, 20, 24 | 150 ml / 8 oz |

A: 100 e 150 ml quase não são usados (Personalizado cobre), 1 L é garrafa comum, "+200 ml" é um copo pequeno real no botão da notificação, e o 250 fica em 3º no menu Adicionar (perto do 2º pedido pelo beta-user na v0.4.1). Usuários antigos sem lista personalizada passam a ver a lista nova (não é dado do usuário; a regra de não perder dados não se aplica).

## Menu Adicionar (02) com a lista
Ordem: garrafa favorita (foco) → quantidades em ordem crescente, **sem** a igual à favorita → Personalizado → Hoje (12). A regra "250 ml em 2º" da v0.4.1 sai: a ordem crescente é previsível e o usuário agora controla a lista.

## Item em Ajustes
Novo item logo abaixo de **Minha garrafa** (mesmo assunto: o que entra ao registrar).

| Rótulo | Sub-rótulo | Ao escolher |
|---|---|---|
| `SetQuick` | `NotifModeStd` ("Padrão") se `K_QUICK` ausente; `NotifModeCustom` ("Personalizado") se presente | abre o menu Quantidades |

## Menu Quantidades (Menu2)

```
   .-~ Quantidades ~-.        título: SetQuick
  |> 200 ml          |        valores em ordem crescente (1 a 6)
  |  250 ml          |
  |  300 ml          |
  |  500 ml          |
  |  750 ml          |
  |  Adicionar       |        só com menos de 6 valores
  |  Usar padrão     |        só com lista personalizada
   '-.____________.-'
```

| # | id | Rótulo | Sub-rótulo | Visível | Ao escolher |
|---|---|---|---|---|---|
| 1…n | valor em ml | `N + " " + unidade` | — | sempre | abre o menu de ação do valor |
| n+1 | `QUICK_ADD` | `QuickAdd` | — | n < 6 | picker de quantidade, começa no menor valor da grade que ainda não está na lista a partir de 250 ml / 8 oz |
| n+2 | `QUICK_RESET` | `QuickReset` | — | `K_QUICK` presente | Confirmation `ConfirmQuickReset` |

- Foco inicial: item 1. Ao voltar de uma edição, o foco vai para o valor editado/adicionado na posição nova (a lista reordena).
- A garrafa favorita não aparece aqui (é outro ajuste); se um valor for igual a ela, ele fica na lista mas não aparece duplicado no menu Adicionar.

### Menu de ação de um valor (Menu2, 2 itens)
Título = o valor ("250 ml", ≤ 8).

| # | id | Rótulo | Visível | Ao escolher |
|---|---|---|---|---|
| 1 | `QUICK_EDIT` | `QuickEdit` | sempre | picker com o valor atual; confirmar troca o valor e volta **direto** ao menu Quantidades (dois `popView`) |
| 2 | `QUICK_REMOVE` | `QuickRemove` | só com 2 ou mais valores (mínimo 1, para sempre haver o "copo pequeno") | remove sem confirmação e volta ao menu Quantidades (refazer é trivial: Adicionar) |

Foco inicial: Alterar. BACK volta ao menu Quantidades sem mudar nada.

### Picker (GoalPickerView, modo novo `PICK_QUICK`)
- Layout, fontes, toque, repetição ao segurar e confirmação idênticos à 04 (v0.4.1). Título `AddCustomTitle` ("Quantidade"); linha de 81% vazia.
- Faixa/passo da seção "Dados". Valor salvo fora da grade da unidade (ex. 250 ml em oz): começa no mais próximo (8 oz). Confirmar sem mexer não grava nada.
- Confirmar um valor que **já existe** na lista: não duplica; volta ao menu com o foco nesse valor.
- Grava em ml (`round(oz × 29,5735)` em imperial) e reordena.

### Restaurar padrão
Confirmation `ConfirmQuickReset`. Sim: apaga `K_QUICK`, reconstrói o menu (lista padrão, sem o item `QuickReset`), foco no item 1. Não: nada.

## Navegação

| Ação | 5 teclas (FR255/255s/265, fēnix…) | E + B / E + M + B (vívoactive, Venu, Approach) | Touch |
|---|---|---|---|
| Abrir | Opções → Ajustes → Quantidades (START) | botão de cima | toque |
| Navegar nos menus | UP / DOWN | — | swipe cima / baixo |
| Escolher | START | botão de cima | toque no item |
| Picker: ajustar | UP / DOWN (segurar repete) | — | toque na metade de cima/baixo ou swipe (04) |
| Picker: confirmar | START | botão de cima | toque no ✓ |
| Voltar / cancelar | BACK | botão de baixo | swipe para a direita |

Nada depende de MENU. Aparelhos só com E/B ajustam o picker por toque/swipe e confirmam/cancelam pelos 2 botões, como já acontece com a garrafa (06).

## Variações por aparelho
- Menus nativos em todos. Picker: ver a nota de tamanhos novos na 04 ("1500 ml" em NUMBER_HOT no 218 px).
- Sem diferença entre MIP e AMOLED.

## Strings (pior caso 218×218)

| ID | Status | Posição | Limite | Sugestão EN / PT / ES |
|---|---|---|---|---|
| `SetQuick` | **nova** | item de Ajustes **e** título do menu Quantidades | ≤ 12 | "Amounts" / "Quantidades" / "Cantidades" |
| `QuickAdd` | **nova** | item | ≤ 14 | "Add" / "Adicionar" / "Añadir" |
| `QuickReset` | **nova** | item | ≤ 14 | "Use default" / "Usar padrão" / "Usar estándar" |
| `ConfirmQuickReset` | **nova** | Confirmation | ≤ 32 | "Use default amounts?" / "Usar quantidades padrão?" / "¿Usar cantidades estándar?" |
| `QuickEdit` | **nova** | menu de ação | ≤ 14 | "Change" / "Alterar" / "Cambiar" |
| `QuickRemove` | **nova** | menu de ação | ≤ 14 | "Remove" / "Remover" / "Quitar" |

Reutilizadas: `NotifModeStd`, `NotifModeCustom` (sub-rótulo do item), `AddCustomTitle` (picker), `UnitMl`/`UnitOz`.
