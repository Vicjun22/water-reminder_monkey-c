# 08 — Conquistas (tela própria, só leitura, 2 páginas) — v0.5.0

## Objetivo
Mostrar a sequência atual e a melhor sequência em tamanho grande (página 1) e o gráfico dos últimos 7 dias (página 2). Substitui a tela única das Etapas 2–4: com a divisão sobra espaço para números e barras maiores.

## Decisões (v0.5.0)
- **Uma View só** (`AchievementsView`) com estado `_page` (1 ou 2). Trocar de página = mudar `_page` + `requestUpdate()`. Sem `switchToView`, sem animação, sem timer (memória e bateria). Entra sempre na página 1.
- **Scroll infinito** (pedido do usuário, v0.5.0): DOWN / swipe para cima na última página volta à primeira; UP / swipe para baixo na primeira vai à última. Implementado de forma genérica (`PAGES`), vale para qualquer número de páginas.
- **START / botão de cima e toque alternam as páginas** (1 → 2, 2 → 1). Motivo: no vívoactive não há UP/DOWN e o botão de baixo é BACK; sem isso não haveria caminho por botão para a página 2. Com 2 páginas, "alternar" é o mesmo que "ir para a outra".
- BACK sai das Conquistas de qualquer página (volta para Opções), nunca volta para a página 1.

## Indicador de página (estilo nativo Garmin)
Dois pontos na vertical, na borda lateral, centrados em y = 50%.

| Item | Valor (relativo à tela) |
|---|---|
| Lado | lado dos botões que trocam de página: **esquerda** nos Forerunner (UP/DOWN à esquerda), **direita** nos vívoactive (botões à direita). Por configuração de build por aparelho (constante `Caps.DOTS_LEFT`, como `Caps.SOUNDS`), nunca por ID no código. Aparelho novo: direita. |
| Centro x | 7% (esquerda) ou 93% (direita) da largura |
| Centro y | 50% − 2,25% (página 1) e 50% + 2,25% (página 2) da altura |
| Raio | 1,2% da largura, mínimo 3 px (260: 3 px; 390/416: 5 px) |
| Cor | página atual TEXT (preenchido); outra TRACK (preenchido) |

Zona segura: borda externa do ponto a 0,885r do centro (dx 0,884r, dy 0,045r) < 0,96r nas 3 resoluções. Nenhum elemento de conteúdo passa de x 12–88% na faixa y 45–55%, então os pontos nunca encostam no texto/barras.
Validar no simulador contra uma tela nativa de várias páginas; se o nativo usar o outro lado, só muda a constante.

## Página 1 — Sequências

```
            .-~~~~~~~~~~-.
        .-~   Conquistas   ~-.      y=14%  OptAchievements    XTINY/TINY  TEXT_2
      /                       \
     |                         |
     |  (^)  12                .   y=42%  chama + número NUMBER_HOT  STREAK
     |       ##                o   (pontos: lado conforme o aparelho)
     |       dias              |    y=60%  unidade SMALL  TEXT_2
      \  Melhor: 30 dias      /     y=75%  AchBestLine TINY  TEXT_2 / STREAK
        '-.               .-'
            '-.        .-'
```

| Elemento | Posição (centro) | Fonte | Cor | Largura máx. |
|---|---|---|---|---|
| Título | 50%, 14% | XTINY (260), TINY (390/416) | TEXT_2 | 50% |
| Chama + número | grupo centrado em 50%, 42% (chama à esquerda do número, como hoje em `drawGroup`) | número NUMBER_HOT; se não couber, NUMBER_MEDIUM, depois NUMBER_MILD (as 3 resoluções); chama = polígono da 07, altura 70% da altura da fonte do número | STREAK | 76% (chama + espaço + número) |
| Unidade | 50%, 60% | SMALL | TEXT_2 | 60% |
| Melhor | 50%, 75% | TINY; se não couber, XTINY | TEXT_2; STREAK se atual = melhor > 0 | 75% |

- Mudança em relação à Etapa 4: a unidade sai da linha do número e vai para baixo dele (o número cresce de NUMBER_MILD para NUMBER_HOT).
- Conferência em 260 (pior caso): número com topo da caixa em 28% → corda 85% > 76%. "365" em NUMBER_HOT ≈ 33% + chama ≈ 14% + espaço → ~50%: cabe com folga; 5 dígitos (`STREAK_MAX` 99999) descem de fonte pela regra. Unidade "días"/"dias" (4) em SMALL ≈ 18%. Melhor: base em 80% → corda 75%; "Melhor: 365 dias" (16) em TINY ≈ 67% cabe; o pior caso de 18 caracteres (≈ 76%) desce para XTINY (63%).
- Sequência 0: número "0" em STREAK, unidade `UnitDayMany`, chama desenhada (igual à Etapa 4).

## Página 2 — Semana

```
            .-~~~~~~~~~~-.
        .-~     7 dias     ~-.      y=14%  AchWeekTitle       XTINY/TINY  TEXT_2
      /  #     #  #     #     \     y=30%–68%  barras (7 dias, hoje à direita)
     |   #     #  #     #  #   .
     |   #  :  #  #  :  #  #   o
     |   #  :  #  #  :  #  #   |
     |  ---------------------  |    y=68%  linha de base TRACK
      \  Q  Q  S  S  D  S  T  /     y=75%  letras XTINY/TINY
        '-.             _  .-'      y=81%  marca de hoje WATER
            '-.        .-'
```

| Elemento | Posição | Fonte | Cor | Largura máx. |
|---|---|---|---|---|
| Título | 50%, 14% | XTINY (260), TINY (390/416) | TEXT_2 | 50% |
| Barras | 7 colunas de 10%, área x 15–85% (centros em 20%, 30% … 80%); y de 30% a 68% | barra = 7% de largura, centrada na coluna | regras abaixo | 70% |
| Base | y=68%, x 14–86%, 1 px | — | TRACK | — |
| Letras | centro de cada coluna, y=75% | XTINY (260), TINY (390/416) | TEXT_2; hoje TEXT; sem dado TRACK | 70% |
| Marca de hoje | sob a letra de hoje, y=81%, largura 4%, altura 1% (mín. 2 px) | — | WATER | — |

Conferência em 260: canto da barra mais alta à direita (x 83,5%, y 30%) a 0,78r; fim da base (86%, 68%) a 0,81r; letra da direita (base ~79%) a 0,86r; marca de hoje a 0,90r. Tudo < 0,96r. As barras param em x 83,5% e os pontos do lado direito começam em 91,8%.

### Regras das barras (iguais à Etapa 4, só a escala muda)
- Altura = `min(% da meta, 100) / 100 × 38%` da altura da tela; mínimo 2 px se > 0.
- Meta batida: barra cheia, SUCCESS. Não batida (dia passado): proporcional, TEXT_2. 0%: só a base.
- **Hoje** (coluna da direita): SUCCESS se batida; senão WATER.
- Dia sem dado (`HIST_NONE`): sem barra, letra em TRACK.
- Letras: `WeekdayLetters`, índice = dia da semana (domingo = 0), igual ao código atual.

## Navegação

| Ação | FR255 / FR255m / FR265 (botões) | vívoactive 5 / 6 (botões) | Touch (FR265, vívoactive) |
|---|---|---|---|
| Página 1 → 2 | DOWN, ou START | botão de cima | swipe para cima, ou toque em qualquer ponto |
| Página 2 → 1 | UP, ou START | botão de cima | swipe para baixo, ou toque em qualquer ponto |
| UP na página 1 / DOWN na página 2 | nada (consumido) | — | swipe para baixo na 1 / para cima na 2: nada |
| Sair para Opções (qualquer página) | BACK | botão de baixo | swipe para a direita |
| MENU (segurar UP / segurar baixo no va5) | nada (consumido) | nada | — |
| Toque longo | — | — | nada (consumido) |

Mapeamento no delegate: `onNextPage` → página 2 (se já estiver na 2: nada); `onPreviousPage` → página 1 (se já estiver na 1: nada); `onSelect` e `onTap` → alternar; `onBack` → `popView(SLIDE_RIGHT)`; `onMenu`, `onHold` → `true` sem ação. Só chamar `requestUpdate()` quando a página muda.
Se no aparelho o toque gerar também `onSelect`, trocar de página uma vez só (`onTap` retorna `true` e consome).

Redesenho: `onShow` (dados recalculados ali, como hoje) e troca de página. Nada mais.

## Variações por aparelho
- 260 (fr255/fr255m, MIP): título e letras XTINY; pontos à esquerda; raio dos pontos 3 px. Sem toque: DOWN/UP/START/BACK.
- 390 (vívoactive 5/6, AMOLED): título e letras TINY; pontos à direita; páginas por swipe, toque ou botão de cima; sair pelo botão de baixo. va6 sem MENU (nada depende dele).
- 416 (fr265, AMOLED): título e letras TINY; pontos à esquerda; botões e toque completos.
- Número: NUMBER_HOT nas 3 resoluções, com a mesma regra de descida por largura.

## Strings (pior caso 260×260)

| ID | Status | Posição | Limite |
|---|---|---|---|
| `OptAchievements` | reutilizada | página 1, título, y=14% | ≤ 12 |
| `UnitDayOne` / `UnitDayMany` | reutilizadas | página 1, unidade, y=60%, SMALL | ≤ 6 |
| `AchBestLine` | reutilizada (posição nova) | página 1, y=75%, TINY→XTINY; `$1$` = `StreakDaysOne/Many` | ≤ 18 com o valor |
| `AchWeekTitle` | **nova** | página 2, título, y=14%, XTINY/TINY | ≤ 12. Sentido: "últimos 7 dias" (terminam hoje, não é a semana do calendário). Sugestão: "Last 7 days" (11) / "7 dias" / "7 días"; "Últimos 7 dias" (14) não cabe. A Localização decide. |
| `WeekdayLetters` | reutilizada | página 2, letras, y=75% | exatamente 7 caracteres, domingo primeiro |

Nenhuma string para o indicador de página.
