# Auditoria de desempenho — Etapas 3, 4 e revisão de navegação (v0.4.1)

Data: 2026-12-09. Auditor: `performance-auditor`. Nenhum arquivo de produção foi alterado.
Base de comparação: `docs/audits/performance-etapa2.md`.

## 1. Medições

### 1.1 Como medi
- **Memória estática (compilador)**: SDK 9.3.0, `monkeyc.bat -f monkey.jungle -d <aparelho> -o <scratch>\WR-<aparelho>-<dbg|rel>.prg -y c:\Garmin\connectiq-sdk-manager-windows\developer_key -l 3 -w [-r] --build-stats 0`. A saída ficou na pasta temporária da sessão, fora de `bin/`. Os 4 builds compilaram **sem avisos**.
- **Limites**: `appTypes[].memoryLimit` em `%APPDATA%\Garmin\ConnectIQ\Devices\<aparelho>\compiler.json`, e `glance.liveUpdates` em `simulator.json`.
- **Memória em execução (sonda)**: o Memory Viewer é uma janela do simulador e não tem saída por linha de comando, então o "Peak" dele continua sem leitura. Para ter números reais de heap, fiz uma **cópia** do projeto na pasta temporária, acrescentei só lá um arquivo `(:test)` (`MemProbe.mc`) e rodei `monkeydo <prg> <aparelho> /t` no simulador aberto. A sonda mede `System.getSystemStats().usedMemory` antes e depois de cada operação. Ela cria `MainView`, `AchievementsView`, `WaterGlanceView` e `GoalPickerView`, chama `onUpdate` num `BufferedBitmap` do tamanho da tela, arma e para o timer do seletor e simula listas de histórico com 10, 50 e 200 atividades. O projeto não foi tocado. Os 30 testes (24 do projeto e 6 da sonda) passaram nos dois aparelhos.
  - Limitação: no modo de teste o heap total é de 8 MB, e `usedMemory` inclui o executor de testes. Por isso só as **diferenças** valem, não o absoluto. Os tempos (ms) são do PC, não do relógio, e servem só para comparar entre si.
  - O simulador devolve **0 atividades** em `UserProfile.getUserActivityHistory()`. O custo do histórico real foi extrapolado a partir da lista sintética.

### 1.2 Compilador (código + dados estáticos)

| Aparelho | Build | App (foreground) | Background | Glance | PRG |
|---|---|---|---|---|---|
| fr255 | debug | 37.435 B — 7,14% de 524.288 | 4.407 B — 6,72% de 65.536 | 5.619 B — 8,57% de 65.536 | 179.324 B |
| fr255 | release `-r` | 36.604 B — 6,98% | 4.254 B (código 2.905 + dados 1.349) — 6,49% | 5.439 B (código 3.844 + dados 1.595) — 8,30% | 46.892 B |
| vivoactive6 | debug | 37.435 B — 4,76% de 786.432 | 4.407 B — 6,72% | 5.619 B — 8,57% | 184.636 B |
| vivoactive6 | release `-r` | 36.442 B — 4,63% | 4.254 B — 6,49% | 5.439 B — 8,30% | 52.028 B |

Evolução desde a Etapa 2 (release, fr255): o app passou de 25,1 KB para 36,6 KB (+46%), o background de 2,3 KB para 4,3 KB (entraram `Workouts` e `onActivityCompleted`), e o glance é novo (5,4 KB). A folga continua grande.

### 1.3 Sonda no simulador (heap, diferenças em bytes)

| Operação | fr255 | vivoactive6 |
|---|---|---|
| `new MainView()` (8 strings + Timer) | 1.400 | 1.408 |
| `MainView.onShow` + 1º `onUpdate` (textos derivados) | 592 | 592 |
| 20 × `MainView.onUpdate` — sobra depois | 56 | 64 |
| `AchievementsView.onUpdate` — sobra | 56 | 56 |
| `WaterGlanceView.onUpdate` — sobra | 88 | 88 |
| `GoalPickerView.startRepeat` (Timer novo) | 144 | 144 |
| … depois de `stopRepeat` | 48 (Timer liberado) | 48 |
| `Workouts.list()` com 0 atividades | 120 | 120 |
| Lista sintética `[s, d, dayOf]`, 10 / 50 / 200 itens | 520 / 2.320 / 9.064 (≈ **45 B por atividade**) | igual |
| Tempo de PC: 20 × onUpdate Main / Conquistas / Glance | 0 / 16 / 63 ms | 703 / 843 / 234 ms |

**Pico estimado do app**: estático 37 KB + heap da tela principal com menu aberto (Menu2 de 8 itens, poucos KB). Fica abaixo de 60 KB, menos de 12% do limite do fr255. **Background**: 4,3 KB estáticos + ~45 B por atividade do histórico, **sem limite** (veja P2-1). **Glance**: 5,4 KB + menos de 0,2 KB por redesenho.

Pendente com o `tester`: ler o "Peak" no Memory Viewer (File > View Memory) no fr255 e no vivoactive6 pelo roteiro da auditoria da Etapa 2, mais o glance aberto e Simulation > Background Events (temporal **e** activity completed), e anotar os 3 picos neste arquivo.

## 2. Timers e redesenho

### MainView — timer único (`MainView.mc:30, 75`)
Conferi todos os caminhos de `onTimer` (`:391-411`):
- **Ocioso**: `armIdle` (`:155-162`) arma **um único disparo** até a próxima meia-noite + 2 s (`WaterLogic.msToMidnight`, folga de 2.000 ms). Ao disparar, cai no `else` (`:408-409`), confere o dia e rearma para a meia-noite seguinte. Se disparar cedo, rearma para o tempo que falta, com piso de 1 s + 2 s de folga, e **não entra em laço**. Só pede `requestUpdate` se o dia virou (`dayTurned`, `:165-170`). Na prática, é 1 despertar por dia com o app aberto.
- **Aviso de 4 s / "-N ml" de 1 s** (`showNotice`, `:413-420`): disparo único. Ao expirar, `armIdle` + 1 redesenho. **Para.**
- **Segurar START**: 0,5 s e depois 1,0 s, ambos disparo único. Soltar em PRESSED arma a espera de 0,3 s (`PRESS_WAIT_MS`, `:250`), que termina em `pressEvent(PRESS_TIMEOUT)`, depois `armIdle`. **Para.**
- **Animação**: 200 ms repetitivo só nos quadros 1 a 5, depois pausa de disparo único (`:371-389`), e no fim `animDone`, que leva a aviso ou `armIdle`. **Para.**
- `onHide` (`:137-149`) para o timer. `onUpdate` **nunca** chama `requestUpdate`. Não existe laço de redesenho.

Redesenhos por evento: atalho +garrafa = prévia 1 + aviso 1 + fim 1. Animação sozinha = 7, dupla = 13 (como na Etapa 2). Virada do dia = 1.

### MainDelegate — "timers" de 0,3 s / 3 s
O `MainDelegate` **não tem Timer**. Os 0,3 s são o timer único da `MainView`. A expiração de 3 s (`HELD_MAX_MS`, `MainDelegate.mc:17, 68-77`) e o bloqueio de 1 s do BACK são comparações de `System.getTimer()` feitas só quando chega um evento. Custo zero em repouso. Está correto.

### GoalPicker — repetição ao segurar
`startRepeat` cria um `Timer` (`GoalPickerView.mc:124`) e `stopRepeat` o para e solta a referência (`:145-154`). Isso é chamado ao soltar a tecla (`GoalPickerDelegate.mc:34-36`), no `onRelease` do toque (`:87-93`), ao bater no limite (`:137-139`) e em `onHide` (`:162-164`). A sonda confirma que o Timer é liberado: +144 B ao armar, +48 B depois de parar. **É destruído.** O ritmo chega a 60 ms, cerca de 16 redesenhos por segundo, só enquanto o dedo ou a tecla seguram (P4-9).

### AchievementsView
Sem timer. Só redesenha quando o sistema pede (ao mostrar). O gráfico de 7 dias é barato (7 retângulos e 7 letras). Ainda há trabalho evitável dentro do `onUpdate` (P3-5).

### Glance
`simulator.json` dos dois aparelhos tem `glance.liveUpdates: true`. Então o sistema chama `onUpdate` sempre que redesenha o glance enquanto ele está visível, e não só ao abrir. Não há timer nem `requestUpdate` no código, o que está correto. O que pesa é o trabalho repetido em cada redesenho (P2-2).

## 3. Background

- **Evento temporal** (`ReminderService.mc:49-77`): a correção P2-1 da Etapa 2 **foi aplicada**. Fora da janela, o disparo termina depois de 2 a 5 leituras de Storage e `getClockTime`. Com a meta batida, termina depois de mais um `Gregorian.info` e 4 a 6 leituras. `K_DAY` é lido 2 vezes (`goalToday` e `todayTotal`), o que é irrelevante. `Background.exit(null)` sempre é chamado.
- **Frequência**: continua um `Duration` de 24 h por dia. No padrão são 24 disparos por dia, cerca de 10 fora da janela. O item P2-2 da Etapa 2 (evento `Moment` até o início da janela) **segue aberto** (aqui P3-4).
- **Atividade concluída** (`ReminderService.mc:33-47`): 1 disparo por treino, mas cada um percorre o **histórico inteiro** de atividades (P2-1).

## 4. AMOLED

- O trilho do anel agora é `TRACK_AMOLED 0x333333` nos AMOLED (`MainView.mc:86-90`), escolhido pela capacidade `requiresBurnInProtection`. A correção P3-3 da Etapa 2 foi aplicada. A área continua de ~16.360 px no 390×390 e ~18.750 px no 416×416 (cerca de 14% do círculo), mas com 20% de brilho em vez de 33%.
- **Novo**: com a meta batida, o anel inteiro fica `SUCCESS 0x00FF55` **o tempo todo** em que a tela principal estiver aberta (`MainView.mc:441-443, 507-509`), e não só nos ~3 s da animação. São ~16–19 mil px em verde saturado (P3-6).
- O glance usa a cor fixa `TRACK 0x555555` e uma barra de largura total em `SUCCESS` (`WaterGlance.mc:13, 69-75`). A área é pequena (10% da altura do glance) e o efeito é baixo.

## 5. Problemas por prioridade

Nada crítico (P1). A memória tem folga de mais de 88% em todos os contextos e todos os timers param.

### P2 — médio
1. **Histórico de atividades sem limite no background e no app** — `Workouts.mc:18-45` (laço em `:26`, `out.add` + `dayOf` por item em `:36`), chamado por `ReminderService.mc:38` (background, 64 KB) e `Store.mc:395` (app, a cada abertura com a meta inteligente ligada).
   Cada atividade custa ~45 B de heap (medido) e um `Gregorian.info`. A lista inteira é montada mesmo que `lastDuration` só precise da atividade mais recente e `smartPlan` só das de hoje. Com histórico longo, o background (4,3 KB estáticos) pode estourar 64 KB ou o watchdog de execução, e a falha é engolida pelo `catch`. A pergunta pós-treino some sem aviso.
   *Correção:* separar em duas funções sem lista intermediária. (a) `lastDuration`: percorrer o iterador guardando só `maxStart`/`dur`, sem `dayOf`, com memória O(1). (b) Para a meta inteligente, calcular uma vez o início de hoje (`Gregorian.moment` às 00:00) e somar só as atividades com `s >= max(inícioDeHoje, smartLast + 1)`, sem `dayOf` por item. Nas duas, **limitar** a N iterações (ex.: 30) ou parar quando `s` for mais velho que 24 h, se a ordem do iterador for confirmada pelo `connectiq-specialist`. Manter `smartPlan` puro para os testes recebendo só os itens filtrados.
2. **Glance refaz tudo em cada `onUpdate`, com `liveUpdates` ligado** — `WaterGlance.mc:26-28` (`Gregorian.info` + 4 a 7 leituras de Storage), `:33` e `:48-49` (3 `loadResource`), `:35-40` (medição e laço de corte do título) e `:52-58` (até 3 medições de texto).
   *Correção:* em `initialize` (ou no 1º `onUpdate`), carregar `AppName`, `DecimalSep` e `UnitL`, e calcular o título já cortado e a fonte (a largura do glance não muda). Guardar `total`/`goal` da última vez e só remontar o texto e escolher a fonte quando mudarem. As leituras de Storage podem ficar, já que são o único jeito de ver mudanças do app.

### P3 — baixo
3. **Abrir o app repete trabalho de data**: `Store.load` (`Store.mc:165, 196`), `applySmart` (`:394`), `MainView.onShow` (`MainView.mc:104-105`) e `consumePending` (`:123`, e de novo `armIdle` em `:157`). São cerca de 6 a 7 `Gregorian.info` e 2 `refreshTexts` seguidos.
   *Correção:* tirar `refreshTexts()` de `onShow` (`consumePending` já faz) e, em `armIdle`, não chamar `refreshDay` quando o chamador acabou de chamar (parâmetro `check as Boolean`, ou só no disparo do timer).
4. **Evento temporal 24 h por dia** (`Store.mc:489-505`), pendente da Etapa 2 (P2-2 lá). Cerca de 40% dos disparos caem fora da janela.
   *Correção:* a mesma da Etapa 2, com evento `Moment` para o início da próxima janela, validada antes com o `connectiq-specialist`.
5. **Conquistas: strings e data dentro de `onUpdate`** — `AchievementsView.mc:49-50` (2 `loadResource` + `Lang.format`), `:42` (`currentStreak`, que chama `Gregorian.info`) e `:65` (outro `Gregorian.info`).
   *Correção:* montar `bestLine`, `cur` e `dow` em `onShow` e só desenhar em `onUpdate`. Carregar `StreakDaysOne`/`StreakDaysMany` em `initialize`, como já faz a `MainView`.
6. **Anel cheio verde fixo no AMOLED** — `MainView.mc:441-443, 507-509`. Depois da meta, ~14% do círculo fica aceso em `0x00FF55` enquanto o app estiver aberto.
   *Correção:* fora da animação, usar no AMOLED um verde mais escuro para o anel completo (ex.: `0x00AA55`, constante `SUCCESS_RING_AMOLED` escolhida por `requiresBurnInProtection`, como `_track`). No MIP manter `0x00FF55`.

### P4 — mínimo
7. **Alocação de polígono da chama a cada quadro** — `Ui.mc:83-98`, chamado em `MainView.mc:574` (até 7 quadros por recorde) e em `AchievementsView.drawGroup`. São 2 arrays de 11 pontos por desenho. É aceitável. Correção opcional: reaproveitar um array membro.
8. **`MainView` com prévia em `onUpdate`** — `MainView.mc:469` concatena `"+" + Units.vol(...)` e usa `Ui.TRACK` em vez de `_track`. Só 1 redesenho. Opcional: montar em `refreshTexts` e usar `_track`.
9. **Repetição do seletor a 60 ms** — `GoalPickerView.mc:141-142` faz até ~16 redesenhos por segundo enquanto segura. Se o "soltar" se perder, a repetição só para no limite (ex.: peso de 30 a 200 kg, cerca de 11 s).
   *Correção:* piso de 100 ms e um teto de duração (ex.: parar depois de 10 s sem soltar).
10. **Gravações**: um gole normal faz 3 `setValue` (`K_TOTAL`, `K_UNDO`, `K_LAST_LOG`, em `Store.mc:288-290`), +6 quando a meta é batida (`:253-258`) e +1 na animação. A virada do dia faz 5 (`:213-222`). `onStop` só grava se a dica ainda não foi vista. `syncReminder` não registra de novo sem mudança. Isso é aceitável e não exige ação.

## 6. Correções da Etapa 2 conferidas

| Item Etapa 2 | Estado |
|---|---|
| P2-1 background lê tudo antes da janela | **Corrigido** (`ReminderService.mc:52-66`) |
| P2-2 disparos fora da janela | Aberto (P3-4 aqui) |
| P3-3 trilho AMOLED | **Corrigido** (`TRACK_AMOLED`) |
| P3-4 strings em `onUpdate` de Conquistas | Parcial: 5 strings foram para `initialize`, ainda restam 2 (P3-5) |
| P3-5 `MainView.onUpdate` recalcula textos | **Corrigido** (`refreshTexts`) |
| P3-6 aviso velho em `holdStart` | **Corrigido** (`MainView.mc:231-235`) |
| P4-7 rótulos das Opções calculados 2× | **Corrigido** (flag `_shown`, `OptionsMenu.mc:47-60`) |
| P4-10 `cos`/`sin` por quadro | **Corrigido** (tabela `RAYS`) |
