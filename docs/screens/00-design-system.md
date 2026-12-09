# 00 — Design system (Etapa 1)

Vale para todas as telas. Telas 260 (fr255, fr255m), 390 (vivoactive5/6), 416 (fr265).
Notação: `x`, `y` em % da largura/altura a partir do canto superior esquerdo; `r` = raio da tela (50% da largura).

## Paleta (todas existem nas 64 cores do MIP: canais 00/55/AA/FF)

| Nome | Hex | Uso |
|---|---|---|
| BG | `0x000000` | fundo de todas as telas |
| TEXT | `0xFFFFFF` | números principais, texto primário |
| TEXT_2 | `0xAAAAAA` | rótulos, unidades, dica |
| TRACK | `0x555555` | trilho do anel, setas desativadas |
| WATER | `0x00AAFF` | progresso do anel, setas ativas, meta resultante |
| SUCCESS | `0x00FF55` | anel com meta atingida, aviso "+N ml", GoalReached |
| STREAK | `0xFFAA00` | valor da sequência de dias |

Sem transparência (MIP não tem alpha). Sem degradês. Nada de branco em grandes áreas (AMOLED).

## Fontes

Estimativas conservadoras para 260×260 (validar com `dc.getFontHeight()` / `dc.getTextWidthInPixels()`):

| Fonte | Altura ≈ % da tela | Largura média por caractere (texto PT/ES) |
|---|---|---|
| FONT_XTINY | 8% | 3,5% da largura (~9 px) |
| FONT_TINY | 10% | 4,2% (~11 px) |
| FONT_SMALL | 11% | 4,6% (~12 px) |
| FONT_MEDIUM | 13% | 5,4% (~14 px) |
| FONT_NUMBER_MEDIUM | 20% | só dígitos |
| FONT_NUMBER_HOT | 28% | só dígitos |

Fonte por papel e aparelho:

| Papel | 260 | 390 | 416 |
|---|---|---|---|
| Título de tela própria | XTINY | TINY | TINY |
| Rótulo / dica | XTINY | XTINY | XTINY |
| Linha secundária | TINY | TINY | TINY |
| Linha de destaque | SMALL | SMALL | SMALL |
| Aviso "+N ml" | MEDIUM | MEDIUM | MEDIUM |
| Número principal (tela principal) | NUMBER_MEDIUM | NUMBER_MEDIUM | NUMBER_MEDIUM |
| Número editável (metas) | NUMBER_HOT | NUMBER_HOT | NUMBER_HOT |

Regra de encaixe em tempo de execução: se `getTextWidthInPixels(texto, fonte) > largura máxima da linha`, desce um degrau de fonte (ex.: SMALL → TINY → XTINY). Nunca quebrar linha nem truncar texto de tela própria.

Fontes NUMBER_* só têm dígitos e poucos símbolos: nelas só desenhar dígitos.

## Números

- Etapa 1: **sem separador de milhar** em todo o app ("1250", "2500 ml"). Evita lógica por idioma e glifos ausentes nas fontes numéricas. Rever na etapa de unidades.
- Unidade sempre vem de `UnitMl` / `UnitKg`, separada do número por um espaço.

## Zona segura (largura útil por altura)

Largura útil = corda do círculo no raio interno. Usar a borda da linha de texto **mais distante do centro** (topo da linha na metade de cima, base da linha na metade de baixo).

| y da borda | sem anel (raio útil 0,96r) | com anel (raio útil 0,89r) |
|---|---|---|
| 50% | 96% | 89% |
| 40% / 60% | 94% | 87% |
| 30% / 70% | 87% | 80% |
| 25% / 75% | 82% | 74% |
| 20% / 80% | 75% | 66% |
| 15% / 85% | 66% | 55% |
| 10% / 90% | 53% | 39% |

Fórmula: largura (% da tela) = √(k² − d²) × 100, com d = |y − 50%| / 50% e k = 0,96 ou 0,89.
Limites de caracteres das specs = largura útil em 260 ÷ largura média do caractere × 0,85 (margem para acentos e letras largas).

## Anel de progresso (só na tela principal)

- Espessura: **7% de r** (pen width = `round(0,07 × r)`, mínimo 4 px).
- Raio do traço: `r − espessura/2 − 0,01r` (encosta na borda com 1% de folga).
- Trilho: círculo completo em TRACK.
- Progresso: arco em WATER, começa às 12 h e anda no sentido horário; ângulo = 360° × min(total/meta, 1). `drawArc(cx, cy, raio, ARC_CLOCKWISE, 90, 90 − 360·p)`. Se p = 0, não desenhar o arco.
- Meta atingida (total ≥ meta): anel completo em SUCCESS.
- Folga entre anel e texto: 4% de r. Por isso o raio útil para texto com anel é 0,89r.
- `dc.setAntiAlias(true)` onde disponível (`dc has :setAntiAlias`).

## Feedback

- Vibração só se a configuração Vibração estiver ligada e `Attention has :vibrate`.
  - Adição de água: 1 pulso (força 50, 200 ms).
  - Meta atingida (cruzou a meta nesta adição): 3 pulsos (100/300 ms, pausa 150 ms) — substitui o pulso simples.
- Aviso "+N ml": substitui a linha de porcentagem da tela principal por 2 s (timer único), depois volta. Sem animação.
- Redesenho só quando algo muda (adição, fim do aviso, retorno de outra tela).

## Telas nativas

Menu2, ToggleMenuItem e Confirmation usam o visual do sistema; não definir cores nem fontes nelas. Limites de texto nativos (pior caso 260):
- Título de Menu2: **≤ 12 caracteres**.
- Rótulo de item: **≤ 14 caracteres**. Sub-rótulo: **≤ 18 caracteres**.
- Texto de Confirmation: **≤ 32 caracteres** (o sistema quebra em até 3 linhas).

## Toque

- Zonas de toque em % da tela, testadas com `clickEvent.getCoordinates()`.
- Tap e hold no FR255/FR255m não existem: toda ação de toque tem equivalente de botão (ver cada tela).
