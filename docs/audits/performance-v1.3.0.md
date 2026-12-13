# Auditoria de performance — v1.3.0 ("Só no pulso" + sons da 1.2.1)

Data: 2026-12-13. Escopo: só o diff `git diff master` da branch `versao-1.3.0`
(`source/Wrist.mc`, `NotifMenu.mc`, `ReminderService.mc`, `Feedback.mc`, mais `Reminder.mc`/`Store.mc`/strings).
Nenhum código de produção foi alterado.

## Como foi medido

- Compilador do SDK 9.3.0, `monkeyc -d <id> -f monkey.jungle -l 3 -w -r --build-stats 0`, saída em pasta temporária
  (fora de `bin/`). Árvores compiladas: `master` (via `git archive`), branch atual e três variantes
  experimentais montadas em cópia temporária (nada no repositório):
  - **x1**: branch atual sem `Wrist.mc` (chamada no background trocada por `false`, `noHr()` devolvendo `false`);
  - **x2**: `Wrist.mc` enxuto (sem `isOff`, carregando checado primeiro, sem `Toybox has :ActivityMonitor`);
  - **x3**: branch atual com o `Feedback.mc` do `master`.
- Memory Viewer do simulador **não** foi usado: o simulador estava aberto por outra verificação em andamento e
  carregar um `.prg` nele atrapalharia. Pico em tempo de execução fica como pendência (seção final).
- Custo de CPU/bateria: análise do código (número de chamadas nativas e alocações por caminho), sem cronômetro.

## Medições (bytes, fr255; fr265 idêntico em app/bg/glance)

| Build | App | Background | Glance |
|---|---|---|---|
| master (1.2.0) | 65 797 | 7 879 | 11 625 |
| **1.3.0 (branch)** | **67 288** (+1 491) | **8 507** (+628) | **12 253** (+628) |
| x1: sem `Wrist` | 66 468 | 7 889 | 11 635 |
| x2: `Wrist` enxuto | 67 166 | 8 385 | 12 131 |
| x3: `Feedback` da 1.2.0 | 67 094 | 8 507 | 12 253 |

Limites (`compiler.json`): app 512 KB no fr255 (768 KB nos demais), background e glance 64 KB. Uso: app 12,8 %,
background 13,0 %, glance 18,7 %. Folga grande em todos.

Decomposição do app (+1 491 B): `Wrist` + `noHr` ≈ 820 B; `Feedback` (Alerta/Pássaro como `ToneProfile`) ≈ 194 B;
item do menu, `Store.wrist`/`setWrist`, 3 strings ≈ 477 B.

## Por que o glance cresceu

Experimento x1 prova: sem `Wrist.mc` o glance volta a 11 635 B (só +10 B do parâmetro novo de
`Reminder.shouldRemind`). Ou seja, **o compilador põe no glance todo o código `(:background)`, não só o
`(:glance)`**. `Wrist` (`Wrist.mc:11`, anotado só `(:background)`) entra inteiro no glance, embora o glance nunca
o chame. O mesmo já acontecia com `ReminderService` e `Workouts` desde a 1.0.

Dá para reduzir? Não há anotação que exclua código de background do glance. Opções:
- Enxugar `Wrist` (x2): −122 B em app, background e glance. Pouco, e custa a função pura `isOff` usada nos testes.
- Tirar do módulo de background o que só o app usa (`NO_HR_S`, `SCAN_MAX`, `Wrist.mc:15-16`) e levar para
  `NotifFmt`: dezenas de bytes.
- Conclusão: o crescimento é estrutural e pequeno (0,6 KB de 64 KB). **Aceitar.** Registrar no CLAUDE.md a regra
  "código `(:background)` também ocupa o glance", para pesar em funcionalidades futuras de background.

## Problemas por prioridade

### P1 — nenhum

### P2-1 — `noHr()` roda em todo `onShow` do menu Notificações
`NotifMenu.mc:201-210` chama `syncWrist()` em cada `onShow`, inclusive ao voltar de cada submenu/picker
(Modo, Início, Fim, Intervalo, Dias). Com o ajuste ligado e sem FC atual (relógio fora do pulso ou no carregador,
justamente quando a pessoa costuma mexer nos ajustes), `NotifMenu.mc:119-131` varre o histórico de FC de 2 h:
até `SCAN_MAX` = 150 iterações, cada uma com `it.next()` (aloca um `HeartRateSample`) e `Wrist.ageOf` →
`Time.now()` (aloca um `Moment`, `NotifMenu.mc:125`, `Wrist.mc:75`). Fora do pulso, se o firmware grava amostras
inválidas, a varredura vai até o fim da janela (60–120 amostras) a cada retorno de submenu, na thread da UI.
Estimativa: dezenas a ~150 ms por abertura no fr255; memória transitória pequena (< 1 KB, coletada).
No caso comum (no pulso) sai na 1ª linha (`Wrist.current() != 0`, `NotifMenu.mc:115`): custo desprezível.
**Correção:** calcular uma vez por abertura do menu e ao ligar o ajuste; nos retornos de submenu reaproveitar
`_noHr` (por exemplo, flag `_hrChecked` setada no primeiro `onShow` e limpa só em `syncWrist` chamado pelo
delegate). Na varredura, ler `Time.now().value()` uma vez antes do laço e calcular a idade com ele.

### P3-1 — Glance carrega `Wrist` sem usar (+618 B)
Ver seção acima. **Correção:** aceitar; opcionalmente mover `NO_HR_S`/`SCAN_MAX` para `NotifFmt`.

### P3-2 — `SCAN_MAX` = 150 acima do necessário
`Wrist.mc:16`. Histórico a 1 amostra/min dá 120 em 2 h; a saída por idade (`NotifMenu.mc:126`) já encerra antes.
**Correção:** 125 ou manter (é só teto de segurança); impacto só no pior caso.

### P3-3 — Duas chamadas a `Activity.getActivityInfo()` no mesmo disparo
`ReminderService.mc:96`: `Wrist.off()` (`Wrist.mc:65`) e `inActivity()` (`ReminderService.mc:192`) pedem o mesmo
objeto. Só acontece quando o lembrete ia sair e o ajuste está ligado. **Correção (opcional):** ler `info` uma vez e
passar aos dois; ganho de microssegundos, só vale se não aumentar o código.

## Bateria das leituras de FC no background

- `Wrist.off()` só é chamada quando (a) a decisão pura já resultou em lembrete/noturna, (b) não é DND/sono e
  (c) `K_WRIST` está ligado (`ReminderService.mc:95-96`, curto-circuito). Ajuste desligado (padrão) = custo zero.
- `currentHeartRate` é o valor que o sensor óptico já mede; ler não liga sensor nem aumenta a taxa de amostragem.
  `getHeartRateHistory(1, true).next()` lê uma única amostra já gravada. Nenhuma permissão nova, nenhum timer.
- Fora do pulso nada é gravado e o próximo evento temporal (intervalo ≥ 30 min, já existente) tenta de novo:
  **nenhum disparo extra**. O evento temporal continua com a mesma frequência da 1.2.0.
- Custo por disparo positivo: ~3 chamadas nativas e 2–3 objetos pequenos. Desprezível frente ao próprio
  `showNotification`.

## Sons (`Feedback.mc`)

`melody()` monta o array só ao tocar (`Feedback.mc:116-131`) e o `ToneProfile[]` é local a `play`: nada fica no
heap. +194 B de código no app; nenhum impacto em background/glance. Sem problemas.

## AMOLED / redesenho

O diff não toca em telas desenhadas: só um item de Menu2 e um toast (`NotifMenu.mc:261-263`, só ao ligar sem FC).
Sem timers, animações ou `requestUpdate` novos.

## Pendências (simulador / relógio real)

- Pico de memória em tempo de execução de app, background e glance no Memory Viewer (não medido nesta auditoria;
  folga estática > 80 % em todos, risco baixo).
- Tempo real de `noHr()` fora do pulso no fr255 (histórico com 2 h de amostras inválidas).
