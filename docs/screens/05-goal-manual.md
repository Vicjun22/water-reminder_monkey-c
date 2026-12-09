# 05 — Meta manual (tela própria)

## Objetivo
Definir a meta diária diretamente em ml. Mesmo layout e mesma navegação da 04 (reaproveitar a mesma View com parâmetros).

## Esboço

```
            .-~~~~~~~~~~-.
        .-~   Meta diária  ~-.      y=17%  ManualGoalTitle    XTINY/TINY  TEXT_2
      /           ^          ✓\     y=27%  seta cima; check em (87%, 29%)
     |                        |
     |        2500 ml         |     y=47%  valor NUMBER_HOT TEXT + UnitMl SMALL TEXT_2
     |                        |
      \           v          /      y=68%  seta baixo
        '-.                .-'      (sem linha de resultado)
            '-.        .-'
```

## Elementos

Idênticos à 04 (posições, fontes, cores, check), com estas diferenças:
- Título: `ManualGoalTitle`.
- Unidade: `UnitMl`.
- Sem a linha de meta resultante (y=81% fica vazia).
- Valor com 4 dígitos: se o grupo "número + unidade" passar de 80% da largura, descer o número para NUMBER_MEDIUM (provável no 260 — validar no simulador).

## Valores

- Faixa 1000–6000 ml, passo 100 ml, para no limite (seta em TRACK).
- Valor inicial = meta salva; sem meta salva, 2500.

## Textos (pior caso 260×260)

| ID | Posição | Largura máx. | Caracteres máx. |
|---|---|---|---|
| `ManualGoalTitle` | y=17% | 59% | **12** |
| `UnitMl` | ao lado do número | — | 2–3 |

## Navegação

Igual à 04, trocando "±1 kg" por "±100 ml":

| Ação | FR255 / FR255m / FR265 | vívoactive 5 / 6 | Touch |
|---|---|---|---|
| +100 ml | UP | — | toque na metade de cima ou swipe para baixo |
| −100 ml | DOWN | — | toque na metade de baixo ou swipe para cima |
| Confirmar e salvar | START/ENTER | botão de cima | toque no número ou no check |
| Cancelar | BACK | botão de baixo | swipe para a direita |

Confirmar salva só a meta (o peso salvo não muda) e volta para o submenu Meta (03), que atualiza o sub-rótulo de Manual. Confirmar sem mudar não regrava. Zonas de toque, repetição ao segurar e confirmação iguais à 04 (v0.4.1: o número não confirma).

## Variações por aparelho
Iguais à 04.
