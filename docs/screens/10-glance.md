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
