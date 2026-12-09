# 08 — Conquistas (tela própria, só leitura) — Etapas 2–4

## Objetivo
Sequência atual, melhor sequência e os últimos 7 dias (meta batida ou não), numa única tela.

## Decisão: uma tela só
Cabe tudo numa tela sem rolagem (verificado abaixo pela corda em 260). Sem páginas: nenhuma navegação nova, BACK é a única ação, igual em todos os aparelhos.

## Esboço

```
            .-~~~~~~~~~~-.
        .-~   Conquistas   ~-.      y=13%  OptAchievements        XTINY/TINY  TEXT_2
      /     (^) 12 dias       \     y=25%  chama + NUMBER_MILD + unidade SMALL  STREAK
     |    Melhor: 30 dias      |    y=38%  AchBestLine            TINY  TEXT_2
     |   #     #  #     #  .   |    y=48%–72%  barras (7 dias, hoje à direita)
     |   #  :  #  #  :  #  #   |
     |  --------------------   |    y=72%  linha de base TRACK
      \  Q  Q  S  S  D  S  T  /     y=78%  letras dos dias XTINY/TINY
        '-.             _  .-'      hoje: letra TEXT + traço WATER
            '-.        .-'
```

Sem anel (raio útil 0,96r).

## Elementos

| Elemento | Posição (centro) | Fonte | Cor | Largura máx. |
|---|---|---|---|---|
| Título | 50%, 13% | XTINY (260), TINY (390/416) | TEXT_2 | 50% |
| Sequência atual | grupo "chama + número + unidade", 50%, 25% | número NUMBER_MILD; unidade SMALL alinhada pela base; chama = polígono da 07, H = 70% da altura do número | STREAK (chama, número), TEXT_2 (unidade) | 76% |
| Melhor | 50%, 38% | TINY | TEXT_2; STREAK se atual = melhor > 0 | 90% |
| Barras | área x 18,5–81,5% (7 colunas de 9%), y 48–72% | barra = 6% de largura, centrada na coluna | ver regras | 63% |
| Base | y=72%, x 17–83%, 1 px | — | TRACK | — |
| Letras | centro de cada coluna, y=78% | XTINY (260), TINY (390/416) | TEXT_2; hoje TEXT | 63% |
| Marca de hoje | sob a letra, y=83%, largura 4%, altura 2 px (mín. 1% da altura) | — | WATER | — |

Conferência em 260: base das letras em ~82% → corda 71% > 63%; topo das barras 48% → corda 96%. Título: topo em 9% → corda 46%, "Achievements" (12) em XTINY ≈ 42%: cabe.

### Regras das barras
- Altura = `min(total / meta do dia, 1) × 24%` da tela; mínimo 2 px se total > 0.
- Meta batida: barra cheia, SUCCESS. Não batida (dia passado): altura proporcional, TEXT_2 (cinza claro, visível no MIP). Total 0: nada além da base.
- **Hoje** (coluna da direita): SUCCESS se batida; senão WATER (em andamento, não é falha).
- Dia sem dado (antes de instalar o app / antes da migração): sem barra, letra em TRACK.
- Fonte: array de 7 dias (`K_HISTORY`, gravado na virada) + total de hoje. Meta do dia guardada no array (ou só a flag batida/não + % arredondado, a critério do programador).

### Letras dos dias
- Uma string por idioma com 7 letras, índice = `day_of_week` do `Gregorian.info(FORMAT_SHORT)` (1 = domingo): `WeekdayLetters` = EN "SMTWTFS", PT "DSTQQSS", ES "DLMXJVS". Uma chave só, sem lógica por idioma.
- Ambiguidade PT ("S" = seg/sex/sáb, "Q" = qua/qui) e EN ("T", "S"): aceita, é a convenção dos gráficos nativos Garmin. Mitigação: ordem fixa terminando em hoje e hoje destacado (TEXT + traço WATER), então a sequência sempre se lê por posição. ES não tem ambiguidade ("X" = miércoles). Não usar 2 letras: não cabe com folga em 260 (coluna 23 px) e não é convenção.

## Navegação

| Ação | FR255 / FR255m / FR265 | vívoactive 5 / 6 | Touch |
|---|---|---|---|
| Voltar para Opções | BACK | botão de baixo | swipe para a direita |
| START / UP / DOWN / MENU / toque | sem ação | sem ação | sem ação |

Redesenho só no `onShow` (tela estática, sem timer).

## Variações por aparelho
- 260: título e letras XTINY. 390/416: TINY. Demais fontes iguais.
- fr255/fr255m: só BACK. vívoactive: botão de baixo ou swipe.

## Strings (pior caso 260×260)

| ID | Status | Posição | Limite |
|---|---|---|---|
| `AchBestLine` | nova | y=38%, TINY; `$1$` = "365 dias" | ≤ 18 com o valor ("Best: $1$" / "Melhor: $1$" / "Mejor: $1$") |
| `WeekdayLetters` | nova | letras do gráfico | exatamente 7 caracteres, domingo primeiro |
| `AchCurrent` | **removida** | — | a chama + "dias" em STREAK identificam a sequência atual (mesma cor da principal) |
| `AchBest` | **removida** | — | trocada por `AchBestLine` |

Reutilizadas: `OptAchievements`, `UnitDayOne/Many`, `StreakDaysOne/Many` (dentro de `$1$`).
