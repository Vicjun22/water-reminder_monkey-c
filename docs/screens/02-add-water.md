# 02 — Adicionar água (Menu2 nativo + picker Personalizado) — Etapas 2–3

## Objetivo
Registrar uma quantidade em poucos cliques, começando pela garrafa favorita, e desfazer registros de hoje.

## Regras de quantidade (sem teto)
- Toda adição soma o valor inteiro. Único limite: `TOTAL_MAX` (soma só até ele; o aviso mostra o que entrou).
- O menu abre sempre, também depois da meta. Sem título alternativo nem sub-rótulo de corte.
- Valores em ml ou oz conforme 11-units.

## Estrutura do menu

```
   .-~ Beber água ~-.        título: AddWaterTitle
  |> 500 ml          |       item 1 = garrafa favorita, foco inicial
  |  Favorita        |         sub-rótulo AddFavSub
  |  100 ml          |
  |  ...             |       demais opções rápidas (sem repetir a favorita)
  |  750 ml          |
  |  Personalizado   |
  |  Desfazer        |       só se há registro desfazível hoje
  |  +250 ml         |         sub-rótulo = último registro
   '- Segure: +500 ml'       rodapé: HintHold
```

| # | id | Rótulo | Sub-rótulo |
|---|---|---|---|
| 1 | valor da favorita | `"N " + unidade` | `AddFavSub` |
| 2…k | valor | opções rápidas (ml: 100, 150, 200, 250, 300, 500, 750; oz: 8, 12, 16, 20, 24), **sem** a que for igual à favorita | — |
| k+1 | `ADD_CUSTOM` (-1) | `AddCustom` | — |
| k+2 | `ADD_UNDO` (-2) | `AddUndo` | `"+" + N + " " + unidade` (o registro que será desfeito) |

- Foco inicial: item 1 (garrafa favorita). Muda `FOCUS_INDEX` fixo de hoje.
- **Rodapé**: `Menu2.setFooter` com um `Text` `HintHold` (`$1$` = favorita + unidade), XTINY, TEXT_2. Validar com o especialista se o rodapé aparece nos 5 aparelhos; se não, o `AddFavSub` do item 1 passa a ser `HintHold` (≤ 18 ok).
- **Desfazer** fica por último (longe do foco, evita toque acidental). Some quando a pilha está vazia.

## Desfazer: quantos níveis

**Recomendação: até 5 registros de hoje**, em pilha (último a entrar, primeiro a sair).
- Chave nova: array de até 5 valores em ml (`K_UNDO`); grava junto com o total. Custo desprezível.
- Cobre o caso real (toques acidentais em série, ex. atalho repetido) sem virar um "histórico de registros" com tela própria.
- Esvazia na virada do dia, em "Zerar hoje" e ao chegar a 0 itens. Desfazer nunca deixa o total negativo.
- Mais de 5 registros: só os 5 últimos são desfazíveis; para o resto existe "Zerar hoje".
- Escolher Desfazer: tira o último da pilha, subtrai, `popView`; a principal mostra `-N ml` por 1 s (01). Para desfazer mais, abrir o menu de novo.
- Se o total voltar abaixo da meta: a lógica devolve a sequência ao valor anterior (mesmo mecanismo do "Zerar hoje"); a animação de meta não repete no dia (07).
- O desfazer imediato do aviso de 2 s (01) usa a mesma pilha.

## Personalizado (picker, `PICK_AMOUNT`)

```
        .-~   Quantidade   ~-.      y=17%  AddCustomTitle     XTINY/TINY  TEXT_2
      /           ^          ✓\     y=27%  seta; check (87%, 29%)
     |         250 ml         |     y=47%  NUMBER_HOT + unidade SMALL
      \           v          /      y=68%  seta
        '-.                .-'      y=81%  vazio (sem limite a mostrar)
```

- ml: 50–1000, passo 50, início 250. oz: 2–34, passo 2, início 8 (11-units).
- Confirmar: soma o valor inteiro, fecha picker e menu (dois `popView`); a principal mostra aviso/animação.
- Cancelar: volta ao menu. Posições, fontes, toque e navegação idênticos à 04.

## Ações (menu)

| Ação | FR255 / FR255m / FR265 | vívoactive 5 / 6 | Touch |
|---|---|---|---|
| Navegar | UP / DOWN | — | swipe cima / baixo |
| Escolher | START | botão de cima | toque no item |
| Cancelar | BACK | botão de baixo | swipe para a direita |

Ao escolher quantidade: soma, `popView`; a principal mostra o aviso de desfazer (01) e vibra; se cruzou a meta ou bateu recorde, animação (07) e depois o aviso.

## Variações por aparelho
- fr255/fr255m: só botões, inclusive no picker.
- vívoactive 5/6: picker ajustado por toque/swipe; confirmar/cancelar também pelos 2 botões.
- Fontes do picker conforme 04.

## Strings (pior caso 260×260)

| ID | Status | Posição | Limite |
|---|---|---|---|
| `AddFavSub` | nova | sub-rótulo item 1 | ≤ 18 ("Favorite" / "Favorita" / "Favorita") |
| `AddUndo` | nova | item | ≤ 14 ("Undo" / "Desfazer" / "Deshacer") |
| `HintHold` | nova (definida na 01) | rodapé do menu, XTINY | ≤ 17 com `$1$` |
| `AddTitleReached` | **removida** | — | sem teto |
| `AddLimitResult` | **removida** | — | sem teto |

Reutilizadas: `AddWaterTitle`, `AddCustom`, `AddCustomTitle`, `UnitMl`/`UnitOz`.


## Revisão de navegação v0.4.1 (vale sobre o resto deste arquivo)
- Ordem: favorita, **250 ml** (8 oz em imperial) logo depois se não for a favorita, as demais rápidas, Personalizado, Desfazer.
- O desfazer imediato do aviso (01) agora dura 4 s.
- Picker Personalizado: confirmar só com START ou no ✓; segurar repete o ajuste (04).

## v1.1.0 (vale sobre o resto deste arquivo)
- **Ordem**: garrafa favorita (foco) → quantidades rápidas de `K_QUICK` em ordem crescente, sem a igual à favorita (13) → Personalizado → **Hoje** (12).
- A regra "250 ml em 2º" sai (a lista é do usuário, em ordem crescente; ver a lista padrão proposta na 13).
- **"Desfazer" sai** e dá lugar ao item **Hoje** (`AchToday`, sub-rótulo = registro mais recente com hora, "Antes" ou "Sem registros"), sempre visível. A seção "Desfazer: quantos níveis" acima fica obsoleta: a lista guarda até 30 registros e apaga qualquer um.
- Máximo de itens: 1 + 6 + 2 = 9 (antes eram até 10).
- Rodapé `HintHold` sem mudança.
