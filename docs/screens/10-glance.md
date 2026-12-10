# 10 — Glance (resumo no carrossel) — Etapa 3

## Objetivo
Ver o total do dia e o progresso sem abrir o app. Abrir o app pelo glance é do sistema (START/toque no glance).

## Área útil (do parecer técnico)

| Aparelho | Largura × altura |
|---|---|
| fr255 / fr255m | 176 × 93 |
| fr265 | 275 × 120 |
| vívoactive 5 | 260 × 141 |
| vívoactive 6 | 274 × 146 |

Área retangular: posições em % de `dc.getWidth()`/`getHeight()` do glance. Texto alinhado à esquerda (padrão dos glances nativos), x = 0.

## Esboço

```
+------------------------------------+
| Water Reminder                     |   y=20%  título     TEXT_2
| 1,2 / 2,5 L                        |   y=52%  valor      TEXT
| ██████████░░░░░░░░░░░░░░░░░░░░░░░░ |   y=85%  barra      WATER sobre TRACK
+------------------------------------+
```

## Elementos

| Elemento | Posição | Fonte | Cor |
|---|---|---|---|
| Título | x=0, centro y=20%, à esquerda | `FONT_GLANCE` se existir (`Graphics has :FONT_GLANCE`), senão XTINY | TEXT_2 |
| Valor | x=0, centro y=52%, à esquerda | `FONT_GLANCE_NUMBER` **se** o especialista confirmar os glifos "/", ",", "." e letras; senão MEDIUM → SMALL → TINY pela largura (100%) | TEXT |
| Barra | x 0–100%, centro y=85%, altura 10% (mín. 4 px), cantos arredondados (raio = altura/2) | — | trilho TRACK; progresso WATER com largura `min(total/meta, 1)`; total ≥ meta: barra inteira SUCCESS |

- **Fundo não é pintado**: nada de `clear()`/`fillRectangle` de fundo; texto com fundo `COLOR_TRANSPARENT`. O tema do sistema (AMOLED) decide o fundo.
- Barra em vez de anel: na altura de 93 px um anel ficaria com ~60 px e roubaria largura do texto; barra horizontal é o padrão dos glances nativos (passos, Body Battery). Mesma regra de cor do anel da principal.
- Sem percentual: não cabe com folga ao lado do título no fr255 ("9999%"), e a barra já mostra o progresso.
- Sem teto: o valor real aparece ("3,5 / 2,5 L"); a barra para em 100%.
- Redesenho só quando o sistema chama `onUpdate`; sem timer. Dados lidos pelas funções de `Reminder` (nunca `Store`/`MainView`). Dia diferente de hoje no Storage → total 0.

## Formato do valor

A unidade é a **efetiva** (11-units, v0.5.0): a escolha do usuário em Ajustes → Unidades; se for Automático, o `weightUnits` do relógio. Lida pela mesma função `Reminder.imperial()` do app; o glance nunca lê `weightUnits` direto.
- Hoje a unidade é lida só no `initialize` do glance. Se a view do glance sobreviver a uma sessão do app (conferir no simulador: trocar a unidade no app, sair e olhar o glance), ler a escolha também no `onUpdate` e incluí-la na condição do cache junto com total e meta (uma leitura de Storage a mais, só refaz o texto quando muda).

| Unidade efetiva | Formato | Exemplo |
|---|---|---|
| métrica | litros com 1 casa: `total_L + " / " + meta_L + " " + UnitL` | "1,2 / 2,5 L" (EN "1.2 / 2.5 L") |
| imperial | oz inteiros: `total + " / " + meta + " " + UnitOz` | "41 / 85 oz" |

- Litros: total arredondado **para baixo** a 0,1 L (nunca mostra meta cumprida antes da hora); meta arredondada ao 0,1 L mais próximo; se total ≥ meta, mostrar o total no mínimo igual à meta exibida.
- Separador decimal da string `DecimalSep` (EN ".", PT/ES ","). Inteiro + separador + 1 dígito por concatenação; sem `format("%.1f")` (depende de locale).
- Pior caso: "99,9 / 6,0 L" (12) e "3381 / 203 oz" (13). Em 176 px com MEDIUM (~14 px/char) a regra de fonte por largura desce para SMALL quando preciso.

## Navegação
Do sistema: UP/DOWN ou swipe percorrem o carrossel; START / toque no glance abre o app na principal (01). Nenhuma entrada própria.

## Variações por aparelho
- fr255/fr255m (MIP, 176×93): mesmas cores (64 cores, sem alpha). Valor provavelmente em SMALL.
- fr265 / vívoactive: área maior; o valor tende a ficar no tamanho máximo. Layout idêntico em %.

## Strings (precisam de `scope="glance"`; pior caso 176 px de largura)

| ID | Status | Uso | Limite |
|---|---|---|---|
| `AppName` | alterada (scope glance) | título | já "Water Reminder" (14) em XTINY ≈ 126 px: cabe em 176 |
| `UnitL` | nova | valor | ≤ 2 ("L" nos 3) |
| `DecimalSep` | nova | valor | exatamente 1 ("." / "," / ",") |
| `UnitOz` | nova (definida na 11) | valor | ≤ 3 |

v0.5.0: nenhuma string nova no glance. As strings do menu Unidades (06) não entram no escopo glance.

Se o título ficar em caixa alta no padrão nativo, usar `toUpper()` no código, não outra string.

---

## v0.6.0 — Glance mais vivo e marcador de ritmo (vale sobre o resto deste arquivo)

### Estados da linha de baixo (y = 85%)

| Estado | Desenho |
|---|---|
| total > 0, meta não batida | barra normal (trilho TRACK + progresso WATER) **+ marcador de ritmo** (abaixo) |
| total ≥ meta | barra inteira SUCCESS, sem marcador (sem mudança) |
| **total = 0 e há próximo lembrete** | traço WATER mínimo + `GlanceNext` ("Próximo: 14:00"); **sem trilho cinza, sem marcador** |
| **total = 0 e não há próximo lembrete** (lembretes desligados) | trilho TRACK + traço WATER mínimo no início + marcador de ritmo (se dentro da janela). Sem texto |

```
total = 0, com próximo lembrete            total = 0, lembretes desligados
+------------------------------------+     +------------------------------------+
| Water Reminder                     |     | Water Reminder                     |
| 0,0 / 2,5 L                        |     | 0,0 / 2,5 L                        |
| ▬  Próximo: 14:00                  |     | ▬░░░░░░░░░|░░░░░░░░░░░░░░░░░░░░░░ |
+------------------------------------+     +------------------------------------+
```

- **Traço mínimo**: retângulo arredondado WATER em x = 0, largura 8% da largura do glance (mín. 2 × altura da barra), altura = altura da barra, centro y = 85%. Diz "o dia começou, ainda vazio" sem o cinza "morto".
- **Texto**: x = largura do traço + 4%, centro y = 85%, à esquerda; XTINY; TEXT_2. Largura disponível = 88% do glance (fr255: 155 px). Se não couber, desenhar só a hora (sem o rótulo); nunca truncar.
- **Hora**: formato do relógio (`is24Hour`): 24 h "14:00"; 12 h "2:00 PM" (`TimeAm`/`TimePm`, mesmo formato da 09). Depois do fim da janela, mostra o início de amanhã (só a hora; o contexto basta).
- **Próximo lembrete**: regra do parecer (`1º registro + k·I ≥ max(agora, último lembrete + I, último registro + I, início)`), em `Reminder` `(:glance)`. Com "Por ritmo" ligado (09) o horário mostrado é o próximo disparo possível, não a garantia de lembrete (com total 0 dentro da janela, o usuário está sempre atrasado, então coincidem).
- **Quando não há próximo**: só com lembretes desligados (meta batida não ocorre com total 0). Mostrar a barra vazia com o traço mínimo, sem texto: nada de mensagem negativa ("Lembretes desligados") no carrossel; o usuário desligou de propósito.
- Cache: o texto só é refeito quando muda o minuto do próximo lembrete ou a unidade/idioma de hora; o cálculo é aritmético e roda no `onUpdate` só quando total = 0.
- Validar em fr255: XTINY (~20 px) centrado em 85% de 93 px vai de ~69 a ~89 px; o valor (MEDIUM, centro 52%) termina em ~65 px. Se encostar, valor sobe para 48%.

### Marcador de ritmo na barra
- Posição: x = `largura × fração` (fração da janela de lembretes, igual à 01), limitada a [pen/2, largura − pen/2].
- Forma: retângulo vertical, largura max(2, 1% da largura) (fr255: 2 px; demais: 3 px), altura = altura da barra + 2 × max(2, 25% da altura da barra), centrado em y = 85%. Ultrapassa a barra em cima e embaixo para ser lido sobre WATER e sobre TRACK.
- Cor: TEXT. MIP: cor sólida, sem alpha. AMOLED: poucos pixels.
- Desenhado depois da barra. **Não desenhar** fora da janela, com meta batida ou no estado "total = 0 com próximo lembrete".
- Sem timer: o sistema chama `onUpdate` (`liveUpdates`); a posição é recalculada a cada chamada (aritmética simples).

### Strings v0.6.0 (pior caso: área do fr255, 176 px)

| ID | Status | Posição | Limite | Escopo | Sugestão EN / PT / ES |
|---|---|---|---|---|---|
| `GlanceNext` | **nova** | y=85%, XTINY, após o traço; `$1$` = hora ("14:00" / "10:30 PM") | ≤ 17 com "10:30 PM" (rótulo ≤ 9 com ": ") | **glance** | "Next: $1$" / "Próximo: $1$" / "Próximo: $1$" |
| `TimeAm` / `TimePm` | alteradas (escopo) | hora em 12 h | ≤ 2 | passam a ter `scope="glance"` | "AM" / "PM" |

## Correções v0.6.0 (decisões do comandante; valem sobre as seções acima; a seção v1.1.0 no fim vale sobre estas)
- **Linha de estado** sempre que a meta não está batida e os lembretes estão ligados (não só com total 0): ritmo ligado, dentro da janela e não atrasado → `GlancePace` ("No ritmo"); senão → `GlanceNext` ("Próximo: 14:00"). Lembretes desligados ou meta batida: sem linha de estado.
- **Layout da linha de baixo (85%)**: com total 0 → traço mínimo + texto depois dele (como antes). Com total > 0 → barra encurtada para `largura − texto − 4%` e o texto à direita dela, em XTINY TEXT_2. Se o texto passar de 55% da largura, mostra só a hora. Sem linha de estado, a barra ocupa a largura toda.
- **Marcador de ritmo** sempre que houver barra (posição relativa à largura da barra), dentro da janela.
- **Próximo lembrete**: com "Por ritmo" ligado, pula o horário de início (às 8:00 ninguém está atrasado). Depois do fim da janela, mostra o primeiro disparo de amanhã.
- **Instantâneo por minuto**: o Storage é lido uma vez por minuto do relógio; uma mudança aparece em até 1 min.
- **Título**: encurtado pela corda útil (0,96r) da tela redonda na altura do título, supondo a faixa do glance centrada na vertical e com a borda direita no máximo na borda da tela (bug B2 do vívoactive 6).

---

## v1.1.0 — Título que nunca corta, pausa e dias ativos (vale sobre o resto deste arquivo)

### Áreas novas a conferir (docs/devices-expansion.md)

| Representante | Área | Observação |
|---|---|---|
| fr255s / fr255sm (218 MIP) | **140 × 79** | menor largura |
| fenix7s (240 MIP) | 151 × **63** | menor altura (fēnix 7 / 7X também 63) |
| fenix7 (260 MIP) | 171 × 63 | |
| fr265s (360) | 240 × 104 | |
| fenix9pro51mm (466) | 359 × 130 | maior |

Tudo continua em % de `dc.getWidth()`/`getHeight()` do glance; as regras abaixo decidem fonte e linhas pela medida real (`getFontHeight`, `getTextWidthInPixels`), nunca por id.

### Título (regra decidida pelo comandante, sem cortar letras)
Largura disponível `Wt` = largura do glance limitada pela corda (regra B2 acima). Tentar em ordem; usa o primeiro que couber inteiro em `Wt`:
1. `AppName` em `FONT_GLANCE` (se existir; senão pula para 2);
2. `AppName` em `FONT_XTINY`;
3. `AppNameShort` em `FONT_GLANCE`, depois em `FONT_XTINY`;
4. **sem título** → layout de 2 linhas (abaixo).
O resultado é guardado no cache (só muda com o idioma).

### Layouts verticais

```
3 linhas (com título)                     2 linhas (sem título)
+------------------------------------+    +------------------------------------+
| Water Reminder                     |    |                                    |
| 1,2 / 2,5 L                        |    | 1,2 / 2,5 L                        |
| ██████████░░░|░░░░░░  Próximo: 14:00    | ██████████░░░|░░░░░  Próximo: 14:00|
+------------------------------------+    +------------------------------------+
```

| Linha | 3 linhas (centro y) | 2 linhas (centro y) | Alinhamento |
|---|---|---|---|
| Título | 18% | — | esquerda, x = 0 (como hoje) |
| Valor | 50% | 34% | esquerda, x = 0 |
| Barra / estado | 84% | 74% | barra a partir de x = 0 |

- "Valor e barra centralizados" (decisão do comandante) = o **bloco** valor + barra fica centrado na **vertical** quando não há título; a barra continua do x = 0 e o texto à esquerda, como os glances nativos. (Se o comandante quis centro horizontal: valor centrado em x = 50% e barra com a mesma largura de antes; a única diferença é o alinhamento do valor.)
- **Regra de altura** (nova, para fēnix 63 px): `hTit + hVal + max(hEstado, hBarra) + 2 × 2 px ≤ h`. Fonte do valor: a maior de `FONT_GLANCE_NUMBER`/MEDIUM → SMALL → TINY que caiba na largura (100%) **e** na altura que sobra. Se nem TINY couber com título, **tirar o título** (passo 4) e recalcular: o valor é mais importante que o título no carrossel.
- Barra: altura 10% de h, mínimo 4 px (63 px → 6 px).

### Conferência nas áreas novas (estimativas; [testar] no simulador)
- **fr255s 140×79**: `AppName` XTINY ≈ 14 × 8 px ≈ 112 px — deve caber. Valor TINY: "99,9 / 6,0 L" ≈ 108 px, "3381 / 203 oz" ≈ 117 px ✓. Altura: 16 + 20 + 16 + 4 = 56 ≤ 79 ✓.
- **fenix7s 151×63**: altura 15 + 19 (SMALL) + 15 + 4 = 53 ≤ 63 ✓, mas sem folga: se `FONT_GLANCE` passar de ~17 px, a regra de altura tira o título. Largura ✓.
- Linha de estado com barra (≤ 55% da largura): 140 px → 77 px ≈ 10 caracteres XTINY. "Próximo: 14:00" (14) não cabe → só "14:00" (regra existente).

### Estados novos da linha de estado (prioridade, só com lembretes ligados e meta não batida)

| # | Condição | Texto | Desenho |
|---|---|---|---|
| 1 | **pausado hoje** (`K_PAUSE_DAY` = hoje) | `GlancePaused` ("Pausado hoje") | ver "Pausa" |
| 2 | próximo lembrete **não é hoje** (hoje inativo, ou depois do fim da janela) | `GlanceNext` com `$1$` = `dia + " " + hora` → "Próximo: seg 8:00" | igual ao `GlanceNext` de hoje |
| 3 | ritmo em dia | `GlancePace` (sem mudança) | — |
| 4 | próximo lembrete hoje | `GlanceNext` só com a hora (sem mudança) | — |

- **Dia**: abreviação do sistema, `Gregorian.info(momento, Time.FORMAT_MEDIUM).day_of_week` (no idioma do relógio, sem string nova), em minúsculas como vier do sistema. Mostrado sempre que o próximo lembrete não for hoje, **inclusive amanhã** (com dias ativos, "8:00" sozinho seria ambíguo). Substitui o "depois do fim, só a hora" da v0.6.0.
- **Próximo dia**: primeiro dia ativo depois de hoje (até 7 dias à frente), no horário do primeiro disparo daquele dia (mesma regra de ritmo da v0.6.0).
- **Encaixe sem truncar** (nas duas larguras: 88% com total 0; 55% com barra): "Próximo: seg 8:00" → "seg 8:00" → sem texto (barra inteira). **Nunca** mostrar a hora sem o dia quando não for hoje.
- Pior caso: "Próximo: sáb 10:30 PM" (21); com total 0 em 140 px: 123 px ≈ 15 car. → "sáb 10:30 PM" (12) ✓.

### Pausa
- Total 0 (traço mínimo + texto em 88%): "Pausado hoje" (12 ≈ 96 px no fr255s) cabe.
- Total > 0 (barra + texto em 55%): se `GlancePaused` não couber, desenhar o **símbolo de pausa** no lugar do texto: duas barras verticais TEXT_2, cada uma com largura max(2 px, 1,5% da largura) e altura = altura da barra + 50%, vão igual à largura, à direita da barra encurtada. É o ícone universal de pausa, desenhado com primitivas (sem bitmap, sem string).
- Pausado: o **marcador de ritmo continua** (ritmo é sobre beber, não sobre lembretes).
- Lembretes desligados: sem linha de estado (sem mudança). Meta batida: sem linha (sem mudança).

### Strings v1.1.0 do glance (`scope="glance"`; pior caso 140 px)

| ID | Status | Uso | Limite | Sugestão EN / PT / ES |
|---|---|---|---|---|
| `AppNameShort` | **nova** | título curto (passo 3) | ≤ 8 | "Water" / "Água" / "Agua" (DE "Wasser", FR "Eau", IT "Acqua"): palavra da categoria no idioma, não abreviação da marca |
| `GlancePaused` | **nova** | estado 1 | ≤ 14 | "Paused today" / "Pausado hoje" / "Pausado hoy" |
| `GlanceNext` | reutilizada | `$1$` passa a aceitar "seg 8:00" | — | — |
