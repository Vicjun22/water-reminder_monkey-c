# 11 — Unidades oz / lb — Etapa 3

## Objetivo
Mostrar ml/kg ou oz/lb sem mudar nada guardado. Desde a v0.5.0 a unidade vem da escolha em Ajustes → Unidades (06), com Automático (segue o relógio) como padrão. Sem tela própria aqui: regras de exibição e de entrada para todas as telas.

## Escolha da unidade (v0.5.0)
- **Unidade efetiva** = escolha do usuário em Ajustes → Unidades (06):
  - Métrico → **métrica** (ml e kg).
  - Imperial → **imperial** (oz e lb).
  - Automático (padrão; chave ausente ou inválida) → segue o relógio: `System.getDeviceSettings().weightUnits == UNIT_STATUTE` → imperial; senão métrica. É o comportamento da 0.4.2.
- Uma função só decide (hoje `Reminder.imperial()`, que passa a ler a chave da escolha, sugestão `K_UNITS = 30`, 0/1/2), usada pelo app, pelo glance e pelo background. Nenhum outro lugar lê `weightUnits`.
- Lida ao abrir o app, de novo ao escolher no menu Unidades (`Units.init()`), e no glance/background quando montam texto. Trocar a escolha ou a configuração do relógio só muda a exibição; **nada é convertido no Storage**.
- Métrico com o relógio em imperial (ou o contrário) é válido em tudo: pickers, menu Adicionar, notificação e glance usam a unidade efetiva, nunca a do relógio.

## Armazenamento (do parecer técnico)
- Água sempre em **ml** (inteiro). Peso em **décimos de kg** (migração do kg inteiro: ×10).
- Entrada em oz: `ml = round(oz × 29.5735)`. Entrada em lb: `dkg = round(lb × 4.53592)`.
- Exibição: `oz = round(ml / 29.5735)`, `lb = round(dkg / 4.53592)`. Sempre **inteiros**, sem casas decimais (exceto litros no glance, 10).
- A meta por peso continua calculada em kg/ml (35 ml/kg, múltiplo de 50 ml, 1000–6000 ml) e só é exibida convertida.

## Valores por unidade

| Uso | Métrica | Imperial |
|---|---|---|
| Opções rápidas (02) | 100, 150, 200, 250, 300, 500, 750 ml | **8, 12, 16, 20, 24 oz** (237, 355, 473, 591, 710 ml) |
| Personalizado (02) | 50–1000 ml, passo 50, início 250 | 2–34 oz, passo 2, início 8 |
| Garrafa favorita (06) | 100–1500 ml, passo 50, padrão 500 | 4–50 oz, passo 2 |
| Meta manual (05) | 1000–6000 ml, passo 100, padrão 2500 | 36–200 oz, passo 4 |
| Peso (04) | 30–200 kg, passo 1, padrão 70 | 67–440 lb, passo 1, padrão 154 |
| Meta inteligente (Etapa 4) | +500 ml/h, teto +1500 | igual internamente; exibido convertido |

- Picker aberto com um valor salvo fora da grade da unidade (ex. favorita 500 ml = 17 oz): começa no valor válido mais próximo (16 oz). Só grava se confirmar.
- A favorita em oz que coincide com uma opção rápida tira essa opção do menu (02), igual ao ml.
- Limites dos pickers em lb ficam dentro de 30–200 kg (66 lb < 30 kg, 441 lb > 200 kg).

## Como os textos mudam
- Nenhuma string contém "ml" ou "kg" fixo. Toda unidade vem de `UnitMl`/`UnitOz` ou `UnitKg`/`UnitLb`, concatenada com um espaço: "500 ml" ↔ "17 oz", "70 kg" ↔ "154 lb".
- Strings com número + unidade passam a receber o conjunto pronto em `$1$` (ex. `WeightGoalResult` "Meta: $1$" com `$1$` = "85 oz").
- Larguras: oz/lb têm menos dígitos que ml para o mesmo volume, então todos os limites calculados em ml continuam valendo.

| Tela | Métrica | Imperial |
|---|---|---|
| Principal (01) | "1250 / 2500 ml", aviso "+500 ml" | "42 / 85 oz", aviso "+17 oz" |
| Meta por peso (04) | "70 kg", "Meta: 2450 ml" | "154 lb", "Meta: 83 oz" |
| Glance (10) | "1,2 / 2,5 L" | "42 / 85 oz" |
| Notificação (09) | corpo "1250 / 2500 ml", botão "+500 ml" | "42 / 85 oz", "+17 oz" |

## Strings (pior caso 260×260)

| ID | Status | Posição | Limite / escopo |
|---|---|---|---|
| `UnitOz` | nova | todas as telas | ≤ 3 ("oz" nos 3); `scope` background **e** glance |
| `UnitLb` | nova | 04, 03 | ≤ 3 ("lb" nos 3) |
| `UnitMl` | alterada (escopo) | todas | passa a ter `scope` background e glance (corpo e botão da notificação) |
| `WeightGoalResult` | alterada | 04, y=81% | "Meta: $1$" (sem "ml"); ≤ 15 com `$1$` até "6000 ml" |
| `AnimGoalToday` | alterada | 07 | "$1$ hoje" (sem "ml"); ver 07 |
| `ReminderBody` | alterada (background) | 09 | ver 09 |

Strings do menu Unidades (v0.5.0): `SetUnits`, `UnitsTitle`, `UnitsAuto`, `UnitsMetric`, `UnitsImperial`, `UnitsMetricSub`, `UnitsImperialSub` — posições e limites na 06. Nenhuma precisa de `scope` background/glance: lá só se usam `UnitMl`/`UnitOz`/`UnitL`, escolhidas pela unidade efetiva.
