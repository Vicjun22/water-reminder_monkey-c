# 04 — Meta por peso (tela própria)

## Objetivo
Ajustar o peso (kg) e ver na hora a meta diária resultante (35 ml/kg, arredondada para o múltiplo de 50 ml mais próximo). Confirmar salva peso e meta.

## Esboço

```
            .-~~~~~~~~~~-.
        .-~      Peso      ~-.      y=17%  WeightTitle        XTINY/TINY  TEXT_2
      /           ^          ✓\     y=27%  seta cima (WATER); check em (87%, 29%)
     |                        |
     |          70 kg         |     y=47%  valor NUMBER_HOT TEXT + UnitKg SMALL TEXT_2
     |                        |
      \           v          /      y=68%  seta baixo (WATER)
        '-. Meta: 2450 ml .-'       y=81%  WeightGoalResult   XTINY/TINY  WATER
            '-.        .-'
```

Sem anel nesta tela (raio útil para texto 0,96r).

## Elementos

| Elemento | Posição | Tamanho / fonte | Cor |
|---|---|---|---|
| Título | x=50%, y=17% | XTINY (260), TINY (390/416) | TEXT_2 |
| Seta para cima | x=50%, y=27% | triângulo, largura 8%, altura 4% | WATER; TRACK no limite (200 kg) |
| Valor | grupo "número + espaço + unidade" centralizado em x=50%; centro vertical y=47% | número NUMBER_HOT; unidade SMALL alinhada pela base do número | número TEXT; unidade TEXT_2 |
| Seta para baixo | x=50%, y=68% | triângulo, largura 8%, altura 4% | WATER; TRACK no limite (30 kg) |
| Meta resultante | x=50%, y=81% | XTINY (260), TINY (390/416) | WATER |
| Check (dica de confirmar) | x=87%, y=29% (posição do botão START/de cima, 30° acima da horizontal, raio 0,85r) | traço em V, largura 5% | TEXT |

O check aparece em todos os aparelhos (START/botão de cima fica nessa posição em todos).
Grupo do valor > 80% da largura: descer para NUMBER_MEDIUM (não ocorre com 2–3 dígitos; regra de segurança).

## Valores

- Faixa 30–200 kg, passo 1 kg, sem volta circular (para no limite). Valor inicial = peso salvo; sem peso salvo, 70.
- Meta = round(peso × 35 / 50) × 50 ml. Atualiza a cada ajuste.

## Textos (pior caso 260×260)

| ID | Posição | Largura máx. | Caracteres máx. |
|---|---|---|---|
| `WeightTitle` | y=17% | 59% | **12** |
| `WeightGoalResult` | y=81%; formato com `$1$` = `meta + " " + UnitMl` (até 7 caracteres, ex. "7000 ml") | 66% | **15** no total → parte fixa ≤ **8** (ex.: "Meta: $1$") |
| `UnitKg` | ao lado do número | — | 2–3 |

## Navegação

| Ação | FR255 / FR255m / FR265 | vívoactive 5 / 6 | Touch (FR265, vívoactive) |
|---|---|---|---|
| +1 kg | UP | — | toque na metade de cima (fora das zonas abaixo) ou swipe para baixo (`onPreviousPage`) |
| −1 kg | DOWN | — | toque na metade de baixo (fora das zonas abaixo) ou swipe para cima (`onNextPage`) |
| Confirmar e salvar | START/ENTER | botão de cima | toque no check (o número não confirma, v0.4.1) |
| Cancelar | BACK | botão de baixo | swipe para a direita |
| MENU (FR) | sem ação | — | — |

Zonas de toque, em ordem de prioridade:
1. Check: círculo de raio 10% da largura em (87%, 29%) → confirmar.
2. ~~Número → confirmar~~ (removido na v0.4.1: tocar no número ajusta como a metade correspondente).
3. y < 50% → +1; y ≥ 50% → −1.

Confirmar: salva peso e meta, `popView` para o submenu Meta (03), que atualiza os sub-rótulos. Cancelar: volta para o submenu Meta sem salvar. Confirmar sem mudar o valor não regrava o valor salvo (só aplica a meta do peso salvo).
Sem vibração nesta tela. No limite, a seta correspondente fica TRACK e o ajuste não faz nada.

## Variações por aparelho

- **fr255 / fr255m**: só botões (UP/DOWN/START/BACK). Toque não se aplica.
- **fr265**: botões e touch completos.
- **vívoactive 5 / 6**: ajuste só por toque/swipe (não há UP/DOWN); confirmar/cancelar também pelos dois botões.
- Título e meta resultante: XTINY no 260, TINY no 390/416. Demais fontes iguais nos três tamanhos.


## Revisão de navegação v0.4.1 (vale sobre o resto deste arquivo)
- Segurar UP/DOWN (ou manter o dedo na metade de cima/baixo) repete o ajuste: 1º passo em 0,5 s, depois cada vez mais rápido (250 ms → 60 ms); para no limite. Timer só existe enquanto segura.
- O soltar da tecla que abriu o picker (vindo de um menu) não arma confirmação: só confirma um START apertado dentro do picker.

## v1.1.0 — Tamanhos novos (vale para todos os modos do picker: peso, meta, garrafa, Personalizado, hora, quantidades da 13)
- **218 (fr255s, sem toque)**: grupo do valor "1500 ml" / "6000 ml" / "440 lb" em NUMBER_HOT + unidade SMALL precisa caber em 80% = 174 px; se não couber, a regra existente desce para NUMBER_MEDIUM. Verticalmente, NUMBER_HOT (centro 47%) não pode encostar nas setas (27% e 68%): se `hNum/2 > 18% da altura`, descer para NUMBER_MEDIUM. Hora "22:30" + "PM": mesma regra. Título (17%) e linha de 81%: XTINY; "Meta: 6000 ml" na base (corda a 85% ≈ 66% = 144 px) no limite → `drawFit`.
- **Check** (87%, 29%) continua na posição do botão de cima em todos os redondos (raio 0,85r). Zona de toque do check (raio 10% da largura) só onde há toque.
- **240 / 280 MIP com toque**: como o 260. Toque na metade de cima/baixo sem mudança.
- **360–466 AMOLED**: título e linha de 81% em TINY (coluna grande). Seta 8% × 4% e check 5% crescem com a tela; pen do check max(2, 1% da largura).
- **E + B (vívoactive 6, Venu 4, Approach S72)**: ajuste só por toque/swipe; confirmar pelo botão de cima ou ✓; cancelar pelo botão de baixo. Segurar o botão de cima não ajusta (é confirmar).
- **5 teclas sem toque com tela AMOLED (Instinct AMOLED)**: como o FR255. Segurar UP no picker também é MENU do sistema (pendência já conhecida da v0.4.1; validar no relógio).
