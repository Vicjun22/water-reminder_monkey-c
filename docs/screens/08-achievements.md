# 08 — Conquistas (tela própria, só leitura, 5 páginas) — v0.6.0

## Objetivo
Reunir tudo o que motiva o usuário a continuar: sequência e recorde (com aviso de "falta pouco"), gráfico dos últimos 7 dias com o valor de cada dia, calendário dos últimos 30 dias, medalhas (marcos) e estatísticas. Substitui a versão de 2 páginas (v0.5.0).

## Decisões (v0.6.0)
- **5 páginas, não 4** (desvio justificado do "4 páginas" do CLAUDE.md):
  1. **Sequências** — número grande, melhor sequência, "falta pouco para o recorde".
  2. **7 dias** — barras + linha tracejada da meta + seleção de barra (valor e data).
  3. **30 dias** — calendário de pontos.
  4. **Marcos** — 5 medalhas.
  5. **Estatísticas** — média, total, dias com meta, melhor dia.
  Por que 5: em 260 px o calendário de 30 pontos precisa de ~50% da altura (cabeçalho + 5 semanas) e as barras de 7 dias legíveis com a linha da meta e a linha de valor da seleção precisam de ~55%. Não cabem juntas. Trocar as barras por 30 barras finas (2,3% de largura, ~6 px) deixaria a seleção por toque impossível e o rótulo de dia ilegível; trocar o calendário por barras perderia o "calendário de pontos" pedido (item 5). Juntar o calendário com as estatísticas também não cabe (4 linhas de estatística ocupam a faixa central inteira). Cada página fica com um único assunto, como as telas nativas de histórico da Garmin.
- **Ordem**: sequências primeiro (é o motivo de abrir a tela); 7 → 30 dias juntos (mesmo assunto em zoom crescente); marcos e estatísticas por último (consulta menos frequente). Scroll infinito: depois da 5 vem a 1.
- **Uma View só** (`AchievementsView`), estado `_page` (1–5) e `_sel` (−1 = sem seleção; 0–6 = barra selecionada na página 2). `PAGES = 5` (o código já é genérico). Sem timer, sem animação. Entra sempre na página 1, sem seleção.
- **Cache**: todos os textos e números das 5 páginas são montados em `onShow` (e não em `onUpdate`). `onUpdate` só desenha. Redesenho só em `onShow`, troca de página e troca de seleção.
- BACK sai das Conquistas de qualquer página (fora do modo de seleção).

## Indicador de página (5 pontos)
Cinco pontos na vertical, na borda lateral, centrados em y = 50%.

| Item | Valor (relativo à tela) |
|---|---|
| Lado | `Caps.DOTS_LEFT`: esquerda nos Forerunner, direita nos vívoactive (sem mudança) |
| Centro x | 7% (esquerda) ou 93% (direita) da largura |
| Centro y | 50% + (i − 3) × 4,5% da altura, i = 1…5 → 41%, 45,5%, 50%, 54,5%, 59% |
| Raio | 1,2% da largura, mínimo 3 px |
| Cor | página atual TEXT; demais TRACK (preenchidos) |

Zona segura: ponto extremo (7%, 41%) → borda externa a 0,90r < 0,96r. Nenhum conteúdo nas 5 páginas entra em x < 12% ou x > 88% na faixa y 39–61%.
Código: `drawDots` passa a ser um laço `for (i = 1; i <= PAGES; i++)` com `dy = (i − (PAGES + 1) / 2.0) × 4,5%`.

---

## Página 1 — Sequências

```
            .-~~~~~~~~~~-.
        .-~   Conquistas   ~-.      y=14%  OptAchievements     XTINY/TINY  TEXT_2
      /                       \
     |  (^)  12                .   y=38%  chama + número      NUMBER_HOT  STREAK
     |       ##                o
     |       dias              |    y=57%  unidade             SMALL  TEXT_2
      \  Melhor: 14 dias      /     y=69%  AchBestLine         TINY→XTINY
        '-. Recorde em 3 dias.-'    y=79%  AchNear*            XTINY/TINY  STREAK
            '-.        .-'
```

| Elemento | Posição (centro) | Fonte | Cor | Largura máx. |
|---|---|---|---|---|
| Título | 50%, 14% | XTINY (260), TINY (390/416) | TEXT_2 | 50% |
| Chama + número | grupo centrado em 50%, **38%** (era 42%) | NUMBER_HOT → NUMBER_MEDIUM → NUMBER_MILD | STREAK | 76% |
| Unidade | 50%, **57%** (era 60%) | SMALL | TEXT_2 | 60% |
| Melhor | 50%, **69%** (era 75%) | TINY → XTINY | TEXT_2; STREAK se atual = melhor > 0 | 75% |
| **Falta pouco** (novo) | 50%, 79% | XTINY (260), TINY (390/416) → XTINY | STREAK | 66% |

Conferência em 260: número NUMBER_HOT (28%) ocupa 24–52%, topo em 24% → corda 82% > 76%. Melhor: base 74% → corda 83%. Falta pouco: base em 83% → corda 69,7% (181 px) → ≤ 17 caracteres em XTINY com margem.
Sem a linha "falta pouco", as posições continuam as novas (não recentralizar: evita "pular" ao aparecer).

### Quando mostrar "falta pouco para o recorde"
Definições: `best` = melhor sequência; `cur` = sequência atual; `metHoje` = meta de hoje batida.
- `N` = dias com meta que faltam para **superar** o recorde = `best − cur + 1` (com `cur` contando hoje só se `metHoje`).
- Mostrar se **todas**: `best ≥ 2`; `cur ≥ 1`; `1 ≤ N ≤ 3`; e **não** (`metHoje` e `cur == best`) — nesse caso o recorde já foi igualado/batido hoje e a linha "Melhor" já está em STREAK.
- `N == 1` (só acontece com a meta de hoje ainda aberta): `AchNearOne` ("Recorde hoje!") — bater a meta hoje faz o recorde.
- `N == 2` ou `3`: `AchNearMany` com `$1$` = N ("Recorde em 3 dias"). N conta dias com meta, incluindo hoje se ainda não batida.
- Exemplos: best 10, cur 8 sem meta hoje → N 3 → "Recorde em 3 dias". best 10, cur 10 sem meta hoje → N 1 → "Recorde hoje!". best 10, cur 10 com meta hoje → nada (Melhor em STREAK).
- A noturna (09) usa a regra do especialista para a variante de recorde; aqui a janela é maior (até 3 dias) porque a tela é consultada com calma.

---

## Página 2 — 7 dias (barras, meta e seleção)

```
 sem seleção                          com seleção (dia 3 de 7)
            .-~~~~~~~~~~-.                       .-~~~~~~~~~~-.
        .-~     7 dias     ~-.               .-~     12/12      ~-.   y=14% data
      /                       \            /      1250 ml         \   y=23% valor
     |   #        #     #     .           |   #   +--+  #     #     .
     | - - - - - - - - - - -  o   y≈42,7% | - - - |- |- - - - - -   o
     |   #  #  #  #  #  #  #   |          |   #  #|# |#  #  #  #     |
     |  ---------------------  |  y=68%   |  -----+--+-----------    |
      \  Q  Q  S  S  D  S  T  /   y=75%    \  Q  Q  S  S  D  S  T   /
        '-.             _  .-'    y=81%      '-.      ^      _  .-'
```

| Elemento | Posição | Fonte | Cor |
|---|---|---|---|
| Título (sem seleção) | 50%, 14%, larg. máx. 50% | XTINY (260), TINY (390/416) | TEXT_2 (`AchWeekTitle`) |
| Data (com seleção) | 50%, 14%, larg. máx. 50% | igual ao título | TEXT; `AchToday` se for hoje, senão `DateDM` |
| Valor (com seleção) | 50%, 23%, larg. máx. 66% | TINY (260), SMALL (390/416) → XTINY | ver "Valor" |
| Barras | 7 colunas de 10% (centros 20%…80%), barra 7% de largura; base y=68%; área de 30% a 68% | — | regras abaixo |
| Linha da meta | y = 68% − 38% × 100/150 ≈ **42,7%**, x 14–86% | tracejado: traço 2% da largura, vão 1,5%; pen max(1, 0,5% da largura) → 1/2/2 px | TEXT_2, desenhada **depois** das barras |
| Base | y=68%, x 14–86%, 1 px | — | TRACK |
| Letras | centro de cada coluna, y=75% | XTINY (260), TINY (390/416) | TEXT_2; hoje e selecionado TEXT; sem dado TRACK |
| Marca de hoje | sob a letra de hoje, y=81%, largura 4%, altura 1% (mín. 2 px) | — | WATER |
| Contorno da seleção | retângulo vazio, largura 10% centrado na coluna, de y=29% a 69%, pen 1 px (2 px em 390/416) | — | TEXT |
| Marca da seleção | sob a letra selecionada (se não for hoje), igual à marca de hoje | — | TEXT |

### Regras das barras (v0.6.0: escala até 150% para a linha da meta ter sentido)
- Altura = `min(%, 150) / 150 × 38%` da altura da tela; mínimo 2 px se > 0. A meta (100%) fica sempre na linha tracejada; acima dela = bebeu além da meta (sem teto).
- Meta batida: SUCCESS. Não batida (dia passado): TEXT_2. Hoje não batida: WATER. 0%: só a base. Sem dado (`HIST_NONE`): sem barra, letra TRACK.
- As barras usam o % do dia (cada dia contra a meta daquele dia), por isso a linha da meta é reta.
- Conferência em 260: canto da barra mais alta (83,5%, 30%) a 0,78r; contorno da seleção na coluna da direita (85%, 29%) a 0,82r; fim da linha da meta (86%, 42,7%) a 0,73r. Tudo < 0,96r.

### Valor (linha de 23%, só com seleção)
| Caso | Texto | Cor |
|---|---|---|
| ml do dia conhecido | `N + " " + UnitMl` ou oz (11-units: `round(ml / 29,5735)`) — "1250 ml" / "42 oz" | SUCCESS se meta batida; senão TEXT |
| dia migrado (só % conhecido) | `pct + "%"` — "85%" | TEXT_2 |
| sem dado | `AchNoData` | TRACK |
Hoje usa o total atual (`Store.total`). Data: `DateDM` com dia e mês do dia selecionado, sem zero à esquerda ("5/3", "12/12").

### Modo de seleção
- **Entrar**: START/ENTER (seleciona **hoje**) ou toque numa coluna (seleciona aquela).
- **Mover**: DOWN / swipe para cima / START → dia anterior (para a esquerda). UP / swipe para baixo → dia seguinte (para a direita). UP/DOWN e swipe são circulares entre as 7 barras (hoje ↔ 6 dias atrás). Toque em outra coluna seleciona direto.
- **START na barra mais antiga** sai da seleção e vai para a página 3. Motivo: no vívoactive só o botão de cima avança; sem isso, pelos botões, a página 2 seria um beco sem saída (BACK sai das Conquistas). Assim START "percorre" a página: entrar → 7 dias da direita para a esquerda → próxima página.
- **Sair**: BACK / botão de baixo / swipe para a direita, ou toque fora da área do gráfico (fora de x 15–85% ou y 26–80%), ou toque na coluna já selecionada. Sair mantém a página 2.
- Na seleção, UP/DOWN e swipe vertical **não** trocam de página.
- Cada mudança de seleção = 1 `requestUpdate()`. O texto do valor e da data de cada um dos 7 dias é montado em `onShow` (arrays de 7 strings), não no desenho.

---

## Página 3 — 30 dias (calendário de pontos)

```
            .-~~~~~~~~~~-.
        .-~     30 dias    ~-.      y=14%  AchMonthTitle    XTINY/TINY  TEXT_2
      /  D  S  T  Q  Q  S  S  \     y=25%  cabeçalho (WeekdayLetters, girado)
     |         .  o  *  *  *   .    y=34%  semana 1 (mais antiga)
     |   *  *  o  *  *  .  *   o    y=43%
     |   *  *  *  *  *  *  *   |    y=52%
     |   o  *  *  .  *  *  *   |    y=61%
      \  *  *  (o)            /     y=70%  semana atual; hoje com anel
        '-.               .-'
            '-.        .-'
   * = meta batida   o = parcial   . = 0%   (vazio) = sem dado / futuro
```

| Elemento | Posição | Fonte / tamanho | Cor |
|---|---|---|---|
| Título | 50%, 14%, larg. máx. 50% | XTINY (260), TINY (390/416) | TEXT_2 |
| Cabeçalho | colunas x = 23%, 32%, 41%, 50%, 59%, 68%, 77%; y=25% | XTINY (260), TINY (390/416) | TEXT_2; coluna de hoje TEXT |
| Pontos | mesma grade de colunas; linhas y = 34%, 43%, 52%, 61%, 70% | raio base `Rd` = 2,5% da largura (260: 6 px; 390/416: 10 px) | tabela abaixo |
| Anel de hoje | em volta do ponto de hoje, raio 1,45·Rd, pen 1 px (2 px em 390/416) | — | TEXT |

| Estado do dia | Desenho |
|---|---|
| Meta batida (≥ 100%) | disco cheio raio Rd, SUCCESS |
| Parcial (1–99%) | disco raio 0,6·Rd, TEXT_2 (hoje: WATER) |
| 0% | disco raio 0,35·Rd (mín. 1 px), TRACK |
| Sem dado (`HIST_NONE`), fora dos 30 dias ou futuro | nada |

- **Grade alinhada à semana** (é um calendário): 7 colunas, 5 linhas; a última linha é a semana atual. Coluna de hoje = `(dow − primeiroDia + 7) % 7`. Primeiro dia da semana = `System.getDeviceSettings().firstDayOfWeek` **se existir** (`has`, validar com o especialista); senão domingo. As letras são `WeekdayLetters` giradas a partir do primeiro dia.
- Célula (linha L, coluna C) = `(4 − L) × 7 + (colHoje − C)` dias atrás; < 0 → futuro; ≥ 30 → fora do histórico. Mostra 29 a 35 células, das quais no máximo 30 têm dado. Com hoje na 1ª coluna, o dia mais antigo do histórico (29 dias atrás) não aparece: aceito para manter 5 linhas (6 linhas não cabem em 260 com o título).
- Conferência em 260: canto do cabeçalho (23%, 21%) a 0,79r; anel de hoje no pior canto (23%, 73,6%) a 0,72r. Pontos com 23 px entre centros e 12 px de diâmetro: legíveis.
- AMOLED: área acesa máxima = 30 discos de 12 px em 260 (≈ 1,6% da tela); ok.
- Sem seleção nesta página (só leitura). Detalhe de um dia fica na página 2.

---

## Página 4 — Marcos (medalhas)

```
            .-~~~~~~~~~~-.
        .-~     Marcos     ~-.      y=14%  AchMedalsTitle   XTINY/TINY  TEXT_2
      /   (7)   (30)  (100)   \     y=33%  medalhas 7 / 30 / 100 dias
     |   dias   dias   dias    .    y=46%  rótulos  XTINY  TEXT_2
     |                         o
     |      (365)   (gota)     |    y=62%  medalhas 365 dias / volume
      \     dias    100 L     /     y=75%  rótulos
        '-.               .-'
```

| Elemento | Posição (centro) | Tamanho / fonte | Cor |
|---|---|---|---|
| Título | 50%, 14% | XTINY (260), TINY (390/416) | TEXT_2 |
| Medalhas 7, 30, 100 dias | x = 24%, 50%, 76%; y = 33% | raio `R` = 8,5% da largura (260: 22 px; 390: 33; 416: 35) | ver estados |
| Rótulos da linha 1 | sob cada medalha, y = 46%, larg. máx. 24% | XTINY | TEXT_2 |
| Medalhas 365 dias e volume | x = 37%, 63%; y = 62% | raio R | ver estados |
| Rótulos da linha 2 | y = 75%, larg. máx. 26% | XTINY | TEXT_2 |

Conteúdo de cada medalha:
- Sequência: número ("7", "30", "100", "365") centrado, TINY (260), SMALL (390/416); se passar de 1,5·R de largura, desce para XTINY. Rótulo `UnitDayMany` ("dias").
- Volume (100 L): gota (mesma geometria da 07, `R_gota` = 0,45·R, centro 5% de R abaixo do centro da medalha). Rótulo = volume na unidade efetiva: "100 L" (métrica, `UnitL`) ou "3381 oz" (imperial, `UnitOz`; `round(100000 / 29,5735)`). O marco é sempre 100.000 ml internamente.

| Estado | Desenho (MIP sem alpha, igual em AMOLED) |
|---|---|
| **Acesa** | disco cheio raio R: STREAK (sequência) ou WATER (volume); anel interno BG em 0,8·R, pen 1 px; número em BG (preto) / gota em TEXT |
| **Apagada** | só contorno: círculo raio R em TRACK, pen max(2, 1% da largura); número / contorno da gota em TEXT_2 |

- Conferência em 260: medalha (24%, 33%) — ponto mais distante a 0,77r; rótulo "3381 oz" (7 × 3,5% = 24,5%) em x 24–50%, base 79% → 0,78r. Medalhas da linha 1 entre y 24,5–41,5%: na faixa dos pontos de página (≥ 39%) ficam em x ≥ 21%, longe dos 12%.
- AMOLED: 5 discos acesos ≈ 11% da tela, só nesta página e só enquanto aberta; aceitável. Sem brilho, sem branco em área grande.
- Ordem fixa (não reordena por conquista): facilita achar a próxima medalha.
- Marcos são definitivos: depois de acesos, nunca apagam (Desfazer, Zerar hoje ou queda da sequência não apagam). Bitmask de marcos do especialista.

---

## Página 5 — Estatísticas

```
            .-~~~~~~~~~~-.
        .-~  Estatísticas  ~-.      y=14%  AchStatsTitle   XTINY/TINY  TEXT_2
      /                       \
     | Média 7 dias     2,1 L  .    y=29%  rótulo (esq.)  valor (dir.)
     | Total bebido    123 L   o    y=41%
     | Meta batida   23 de 30  |    y=53%
      \       Melhor dia      /     y=65%  AchStatBest   XTINY  TEXT_2 (centro)
        '-. 3,4 L em 12/12 .-'      y=75%  AchBestDayVal TINY   TEXT  (centro)
            '-.        .-'
```

| Elemento | Posição | Fonte | Cor |
|---|---|---|---|
| Título | 50%, 14%, larg. máx. 50% | XTINY (260), TINY (390/416) | TEXT_2 |
| Linhas 1–3: rótulo | alinhado à **esquerda** em x = 13%; y = 29%, 41%, 53% | XTINY | TEXT_2 |
| Linhas 1–3: valor | alinhado à **direita** em x = 87%; mesmo y | TINY (260), SMALL (390/416) → XTINY | TEXT |
| Rótulo do melhor dia | 50%, 65%, larg. máx. 70% | XTINY | TEXT_2 |
| Valor do melhor dia | 50%, 75%, larg. máx. 74% | TINY (260), SMALL (390/416) → XTINY | TEXT |

Encaixe das linhas 1–3: se `largura(rótulo) + 3% + largura(valor) > 74%`, o valor desce para XTINY; se ainda não couber, o rótulo é desenhado em XTINY e o valor também (nunca truncar). Corda: linha 1 com topo em 24% → 82%; linha 3 base em 58% → 94%. Valor do melhor dia: base 80% → corda 75%.

### Conteúdo (unidades pela 11-units; volumes em **litros** na métrica, como o glance, por serem resumos)
| Linha | Valor | Regra |
|---|---|---|
| Média 7 dias | "2,1 L" / "71 oz" | média dos **7 dias completos antes de hoje** (hoje parcial puxaria a média para baixo), só dias com ml conhecido; arredondada a 0,1 L / 1 oz. Nenhum dia com ml → `AchNoData` (TEXT_2) |
| Total bebido | "12,3 L" / "123 L" / "4159 oz" | acumulado desde a v0.6.0 + total de hoje. Métrica: < 100 L com 1 casa; ≥ 100 L inteiro. Imperial: oz inteiros |
| Meta batida | `AchGoalDaysVal` → "23 de 30" | dias com meta batida / dias com dado, **nos últimos 30 dias** (inclui hoje só se batida; hoje não batida não entra no denominador). Usuário novo vê "3 de 5", nunca "3 de 30" |
| Melhor dia | `AchBestDayVal` → "3,4 L em 12/12" | maior total de um dia (chave melhor dia: ml + dia), comparado também com hoje. Métrica 0,1 L; imperial oz. Data com `DateDM`. Sem melhor dia ainda → `AchNoData` |

- Litros: `DecimalSep` + 1 dígito por concatenação (mesma função do glance, `GlanceFmt.dl`), arredondado ao mais próximo. Sem separador de milhar.
- A chave de "dias com meta" acumulada do especialista não é exibida nesta versão (a linha usa a janela de 30 dias, coerente com a página 3). O comandante decide se a chave fica (uso futuro) ou sai.

---

## Navegação

| Ação | FR255 / FR255m / FR265 (botões) | vívoactive 5 / 6 (botões) | Touch (FR265, vívoactive) |
|---|---|---|---|
| Próxima página (circular) | DOWN; START nas páginas 1, 3, 4, 5 | botão de cima nas páginas 1, 3, 4, 5 | swipe para cima; toque em qualquer ponto das páginas 1, 3, 4, 5; na página 2, toque fora do gráfico |
| Página anterior (circular) | UP | — (avança até dar a volta) | swipe para baixo |
| Página 2: entrar na seleção | START (seleciona hoje) | botão de cima | toque numa coluna |
| Seleção: dia anterior | DOWN ou START | botão de cima | swipe para cima |
| Seleção: dia seguinte | UP | — (START dá a volta passando à página 3) | swipe para baixo; toque direto na coluna |
| Seleção: START no dia mais antigo | sai da seleção e vai à página 3 | idem | — |
| Seleção: sair (fica na página 2) | BACK | botão de baixo | swipe para a direita; toque fora do gráfico ou na coluna selecionada |
| Sair para Opções (fora da seleção) | BACK | botão de baixo | swipe para a direita |
| MENU | nada (consumido) | nada | — |
| Toque longo | — | — | nada (consumido) |

Delegate: `onNextPage`/`onPreviousPage` → mover seleção se `_sel ≥ 0`, senão trocar de página. `onSelect` (sem toque) / `onKey(KEY_ENTER)` (com toque) → página 2: entrar ou avançar seleção; demais páginas: próxima. `onTap` → página 2: zona do gráfico (x 15–85%, y 26–80%) seleciona a coluna `floor((x − 15%) / 10%)`; fora → sai da seleção ou próxima página; demais páginas: próxima. `onBack` → sai da seleção se `_sel ≥ 0`, senão `popView`. Trocar de página sempre zera `_sel`.
Caminho completo só com 2 botões (vívoactive): botão de cima percorre 1 → 2 (entra na seleção, 7 dias) → 3 → 4 → 5 → 1; botão de baixo sai da seleção ou da tela. Custo aceito: 8 toques para passar da página 2 só por botão (o swipe faz em 1).

## Variações por aparelho
- 260 (fr255/fr255m, MIP): títulos, letras, cabeçalho e rótulos em XTINY; valores TINY; pontos de página à esquerda. Só botões.
- 390 (vívoactive 5/6, AMOLED): títulos/letras TINY; valores SMALL; pontos à direita; páginas por swipe, toque ou botão de cima. va6 sem MENU (nada depende dele).
- 416 (fr265, AMOLED): como 390, pontos à esquerda; botões e toque completos.
- Nenhuma posição muda por aparelho; só fontes e espessuras de traço indicadas.

## Strings (pior caso 260×260; todas só no app, sem `scope`)

| ID | Status | Posição | Limite | Sugestão EN / PT / ES |
|---|---|---|---|---|
| `AchNearOne` | **nova** | p.1, y=79%, XTINY/TINY | ≤ 17 | "Record today!" / "Recorde hoje!" / "¡Récord hoy!" |
| `AchNearMany` | **nova** | p.1, y=79%; `$1$` = 2 ou 3 | ≤ 17 com o valor | "Record in $1$ days" / "Recorde em $1$ dias" / "Récord en $1$ días" |
| `AchToday` | **nova** | p.2, y=14% (data da seleção) | ≤ 10 | "Today" / "Hoje" / "Hoy" |
| `DateDM` | **nova** | p.2 y=14%; p.5 y=75% (dentro de `AchBestDayVal`); `$1$` = dia, `$2$` = mês | ≤ 5 com valores | "$2$/$1$" / "$1$/$2$" / "$1$/$2$" |
| `AchNoData` | **nova** | p.2 y=23%; p.5 valores | ≤ 9 | "No data" / "Sem dados" / "Sin datos" |
| `AchMonthTitle` | **nova** | p.3, título, y=14% | ≤ 12 | "30 days" / "30 dias" / "30 días" |
| `AchMedalsTitle` | **nova** | p.4, título, y=14% | ≤ 12 | "Milestones" / "Marcos" / "Hitos" |
| `AchStatsTitle` | **nova** | p.5, título, y=14% | ≤ 12 | "Stats" / "Estatísticas" / "Estadísticas" |
| `AchStatAvg` | **nova** | p.5, rótulo, y=29% | ≤ 12 | "7-day avg" / "Média 7 dias" / "Media 7 días" |
| `AchStatTotal` | **nova** | p.5, rótulo, y=41% | ≤ 12 | "Total drunk" / "Total bebido" / "Total bebido" |
| `AchStatGoal` | **nova** | p.5, rótulo, y=53% | ≤ 12 | "Goal met" / "Meta batida" / "Meta lograda" |
| `AchGoalDaysVal` | **nova** | p.5, valor, y=53% | ≤ 8 com "30 de 30" | "$1$ of $2$" / "$1$ de $2$" / "$1$ de $2$" |
| `AchStatBest` | **nova** | p.5, y=65%, XTINY | ≤ 18 | "Best day" / "Melhor dia" / "Mejor día" |
| `AchBestDayVal` | **nova** | p.5, y=75%, TINY→XTINY; `$1$` = volume, `$2$` = data | ≤ 16 com "12,3 L em 12/12" ou "416 oz em 12/12" (15) | "$1$ on $2$" / "$1$ em $2$" / "$1$ el $2$" |

Reutilizadas: `OptAchievements`, `AchBestLine`, `UnitDayOne`/`UnitDayMany` (p.1 e rótulos da p.4), `AchWeekTitle`, `WeekdayLetters` (p.2 e p.3), `UnitMl`, `UnitOz`, `UnitL`, `DecimalSep` (já existem; no app não precisam de escopo extra).
Nenhuma string para o indicador de página nem para as medalhas além dos rótulos.

## Correções v0.6.0 (decisões do comandante; valem sobre as seções acima)
- Página 2 sem seleção: a linha de 23% mostra o valor de hoje (`AchToday` + valor, ex.: "Hoje 1250 ml"), na cor da regra "Valor". Com seleção, sem mudança.
- Página 3: dia com 0% = contorno vazio (raio 0,6·Rd, 1 px, TRACK), não um disco minúsculo.
- Página 5: sem nenhum dia com dado nos 30 dias, "Meta 30 dias" mostra `AchNoData` (TEXT_2), não "0 de 0".
- Títulos: um só tamanho de fonte para as 5 páginas, escolhido uma vez pelo título mais longo (se algum não couber em 50% no tamanho do aparelho, todos usam XTINY).
- Página 4 no AMOLED (`requiresBurnInProtection`): medalha acesa = anel grosso (0,2·R) na cor da medalha, número/gota na mesma cor. MIP sem mudança.
- "Melhor dia" com hoje: só substitui se hoje for estritamente maior (empate mantém a data antiga, mesma regra da virada).

## v1.1.0 — Tamanhos novos e aparelhos só com E/B (vale sobre o resto deste arquivo)

Classe de tamanho da 00: 218–280 usam a coluna "260"; 360–466 a coluna "390/416". Posições em % sem mudança, salvo o indicado.

### 218 (fr255s/sm, pior caso, sem toque)
| Página | Risco | Regra |
|---|---|---|
| Pontos | raio 1,2% = 2,6 px → mínimo 3 px; espaçamento 4,5% = 9,8 px | ok |
| 1 | NUMBER_HOT da sequência (24–52%) + unidade (57%): se `hNum/2 > 14% da altura`, descer para NUMBER_MEDIUM (cadeia já existe) | [testar] |
| 1 | "Recorde em 3 dias" XTINY em 66% = 144 px | ok em PT/ES; DE/FR pelo `drawFit` |
| 2 | barras 7% = 15 px, colunas 10% = 22 px; letras XTINY | ok; seleção só por botão (sem toque) |
| 3 | `Rd` 2,5% = 5 px; células a 9% = 19,6 px | ok; anel de hoje 1,45·Rd = 8 px |
| 4 | `R` 8,5% = 18,5 px; "365" em TINY precisa caber em 1,5·R = 28 px → cai para XTINY; rótulo "3381 oz" em 26% = 57 px | no limite → `drawFit`; se nem XTINY couber no rótulo, usar só o número ("3381") — a unidade já está no contexto da medalha de volume |
| 5 | rótulo + 3% + valor ≤ 74% = 161 px: pior par "Média 7 dias" + "Sem dados" ≈ 158 px em XTINY | **no limite**. Último degrau novo: vão de 3% → 1%. Localização deve manter os rótulos ≤ 10 caracteres em DE/FR/IT |
| 5 | "12,3 L em 12/12" TINY em 74% | ok com `drawFit` |

### 240 / 280 MIP com toque (fēnix 7S/7X, Enduro)
Como o 260; a seleção de barra por toque (colunas de 10%) dá 24/28 px por coluna: ok.

### 360–466 AMOLED
- Títulos/letras TINY, valores SMALL (coluna grande). Medalhas `R` 8,5% (454: 39 px) e pontos `Rd` (454: 11 px) crescem: área acesa da página 4 continua ≈ 11% da tela (proporcional), com o anel grosso do AMOLED (correções v0.6.0).
- Pen de linhas: max(1, 0,5% da largura) → 2 px; contorno da seleção 2 px.

### Entrada
- **E + B (vívoactive 6, Venu 4, Approach S72)**: idêntico ao vívoactive (botão de cima percorre 1 → 2 (seleção) → 3 → 4 → 5 → 1; de baixo sai). Pontos à direita (padrão do jungle para quem não tem UP/DOWN).
- **5 teclas sem toque (fr255s, Instinct AMOLED)**: idêntico ao FR255; pontos à esquerda.
- **5 teclas + toque (fēnix, epix, fr965…)**: idêntico ao FR265; pontos à esquerda.
- Nenhuma string nova.
