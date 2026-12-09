# Auditoria de desempenho — v0.6.0 (Conquistas PRO, resumo noturno, ritmo, complicação)

Data: 2026-12-09. Auditor: `performance-auditor`. Base de comparação: HEAD `c5b60ab` (v0.5.0) e `docs/audits/performance-etapa4.md`.
Nenhum arquivo de produção foi alterado e nada foi commitado. Todas as medições foram feitas fora do projeto, na pasta temporária da sessão.

## 1. Medições

### 1.1 Como medi
- **Memória estática (compilador)**: SDK 9.3.0, `monkeyc.bat -d <id> -f monkey.jungle -o <scratch>/<id>.prg -y c:/Garmin/connectiq-sdk-manager-windows/developer_key -l 3 -w --build-stats 0`, nos 5 aparelhos. Todos compilaram **sem avisos**. A v0.5.0 foi compilada do mesmo jeito a partir de um `git archive HEAD` extraído na pasta temporária.
- **Limites**: `appTypes[].memoryLimit` em `%APPDATA%/Garmin/ConnectIQ/Devices/<id>/compiler.json` e `glance.liveUpdates` em `simulator.json` (true nos 5).
- **Heap em execução (sonda)**: o Memory Viewer é uma janela do simulador e não tem saída por linha de comando, então **o "Peak" dele não foi lido**. Para ter números reais, fiz uma cópia do projeto na pasta temporária, troquei só lá o ID do app (para não mexer no Storage do app real no simulador) e acrescentei os arquivos `(:test)` `MemProbe.mc` e `MemProbe2.mc`. Depois rodei `monkeydo <prg> <id> /t` no simulador aberto, no fr255 e no vivoactive6. A sonda grava um Storage realista (30 dias de % e de ml, 2 desfazer, medalhas, `K_REG_AT`), mede `System.getSystemStats().usedMemory` antes e depois de cada operação e desenha num `BufferedBitmap` do tamanho da tela (o glance usa 176×93, a área do fr255). **41 testes passaram** (os 36 do projeto e os 5 da sonda) no fr255, e o mesmo no vivoactive6.
  - Limitação: no modo de teste o heap é de 8 MB e inclui o executor de testes, então só as **diferenças** valem. Os tempos são do PC, não do relógio, e servem apenas para comparar entre si.

### 1.2 Compilador (debug, código + dados estáticos)

| Parte | v0.5.0 (fr255) | v0.6.0 (os 5 aparelhos) | Limite | Uso |
|---|---|---|---|---|
| App | 40.349 B (código 32.883 + dados 7.466) | **52.193 B** (código 43.515 + dados 8.678) | 512 KB (fr255) / 768 KB (demais) | 9,96% / 6,64% |
| Background | 4.932 B | **6.828 B** (5.120 + 1.708) | 64 KB | 10,42% |
| Glance | 6.473 B | **9.394 B** (7.220 + 2.174) | 64 KB | 14,33% |

Os números do programador (52,2 / 6,8 / 9,4 KB) estão **confirmados**. O crescimento foi de +29% no app, +38% no background e +45% no glance. A folga continua grande.

### 1.3 Sonda no simulador (heap, diferenças em bytes)

| Operação | fr255 | vivoactive6 |
|---|---|---|
| `new AchievementsView()` (8 strings) | 976 | 992 |
| `AchievementsView.onShow` (cache das 5 páginas: 30 %, 7×4 textos da semana, cabeçalho, 4 estatísticas) | 1.344 | 1.344 |
| 1º `onUpdate` da página 1 (cache de fonte do sistema, não é vazamento) | 608 | 608 |
| 10 × `onUpdate` em cada página 2–5, sobra | 32 | 32 |
| Seleção de barra + `onUpdate`, sobra | 40 | 40 |
| 2º `onShow` (reconstrução), total retido | 2.944 (não cresce) | 2.960 |
| Depois de soltar a view | 608 (só o cache de fonte) | 608 |
| `new MainView()` / `onShow` / 20 × `onUpdate` com marcador de ritmo | 1.400 / 16 / 632 (cache de fonte) | 1.408 / 16 / 632 |
| `Store.load` com virada do dia (2 × 30 posições) | 88 a mais; PC 94 ms | 88; PC 63 ms |
| Um array de 30 Numbers lido do Storage, limpo e rolado | 176 cada | — |
| `new WaterGlanceView()` | 520 | 536 |
| 60 × `glance.onUpdate`, total = 0 (traço + "Próximo"), sobra / PC | 120 B / **281 ms** | 120 B / 890 ms |
| 60 × `glance.onUpdate`, total > 0 (barra + ritmo), sobra / PC | 48 B / **187 ms** | 48 B / 641 ms |
| 60 × só `nextRemind` + 3 leituras + `Time.today` | PC **110 ms** (≈ 1,8 ms cada) | 109 ms |
| `UserProfile.getProfile()` + `sleepTime`/`wakeTime` | **496 B** retidos enquanto vivo | 520 B |
| 20 × `Publish.update` | PC 47 ms (≈ 2,3 ms cada), sobra 104 B | 31 ms |
| 20 × `dayOf` + `todayTotal` + `goalToday` | PC 47 ms | 47 ms |
| `doNotDisturb` existe no simulador | sim | sim |

Tempo de PC de 10 × `onUpdate` por página das Conquistas: fr255 47/0/0/15/0 ms, vivoactive6 406/719/906/719/547 ms. O antialias pesa no simulador, e a página 3 (calendário, até 30 `fillCircle`) é a mais cara. Isso só acontece ao trocar de página.

### 1.4 Pico estimado
- **App (fr255, pior caso: principal → Opções (Menu2) → Conquistas)**: estático 52,2 KB + `MainView` 1,4 KB + `Store` com 2 históricos (≈ 0,35 KB) e escalares (≈ 1 KB) + Menu2 de Opções (poucos KB, medido na Etapa 4) + Conquistas 2,3 KB + cache de fonte 0,6 KB + temporários do `onShow` (< 1,5 KB). Total de **≈ 60–63 KB, cerca de 12% de 512 KB**. Sem risco.
- **Background**: 6,8 KB + `getProfile` 0,5 KB + `ActivityInfo` + dicionário da notificação (< 1 KB). No `onActivityCompleted`, entra também a iteração limitada a 30 atividades. Total de **≈ 9–10 KB, cerca de 15% de 64 KB**.
- **Glance**: 9,4 KB + view 0,5 KB + < 0,2 KB por desenho. Total de **≈ 10 KB, cerca de 16% de 64 KB**.
- **Pendente (`tester`)**: ler o "Peak" no Memory Viewer (File > View Memory) no fr255 e no vivoactive6 com Conquistas aberta nas 5 páginas, glance visível e Simulation > Background Events (temporal e activity completed), e registrar os números aqui.

## 2. Verificação dos pontos pedidos

### AchievementsView (5 páginas)
- **Cache no `onShow`**: correto (`AchievementsView.mc:67-176`). Todos os textos, cores, os 30 % e o cabeçalho do calendário são montados uma vez. O `onUpdate` só desenha.
- **Timer**: nenhum. **Redesenho**: só em `setPage` (`:187-193`) e `select` (`:205-210`), e os dois só pedem redesenho se algo mudou. O `onTap` fora da página 2 sempre troca de página, e isso é intencional.
- **Alocações no `onUpdate`**: pequenas. Ficam `fonts` (`:287`), `xs` (`:427`), `MEDAL_DAYS[i].toString()` (`:435`) e as medições `getTextWidthInPixels` por desenho (`:295`, `:436`, `:458-459`). Sobra medida: 32 B. Veja P3-3.
- **Pico no fr255**: 2,3 KB retidos pela view, irrelevante diante de 512 KB.

### MainView
- **Timer único** mantido. Os caminhos de `onTimer` (`MainView.mc:403-423`) continuam como na Etapa 4: um disparo até a meia-noite + 2 s em repouso, disparos únicos nos avisos e no segurar START, e 200 ms repetitivo só nos quadros 1–5 da animação (`:378`), com parada na pausa (`:389`).
- **Fila de animações**: no máximo 3 em sequência (meta → marco de sequência → 100 L; o recorde é absorvido pelo marco, `WaterLogic.mc:203`). Pior caso ≈ 7,5 s, 18 redesenhos de animação + 2 do aviso e 3 vibrações. É raro (marcos acontecem poucas vezes na vida do app). Aceitável.
- **Marcador de ritmo** (`:538-556`): calculado a cada redesenho, sem timer, conforme a decisão de produto. Custa um `getClockTime`, um `cos` e um `sin` por desenho, desprezível. Observação: com o app parado aberto, o traço fica onde estava (≈ 26°/h na janela padrão de 14 h) até o próximo redesenho. Não sugiro timer.

### Glance
- O texto "Próximo" é reconstruído só quando o **minuto resultante** muda (`WaterGlance.mc:167-173`). Mas `nextRemind`, `Time.now`, `Time.today` e 3 leituras do Storage rodam **a cada `onUpdate`** (`:160-166`). Somado ao resto do `onUpdate` (`dayOf`, `todayTotal`, `goalToday`, `imperial()` com `getDeviceSettings`, `schedule()`, `K_NOTIF_ON`), são **10–14 `Storage.getValue` por desenho**. Medido: 4,7 ms por desenho com total 0 contra 3,1 ms com total > 0 (PC, fr255). Veja P2-4.

### Background
- **Ordem dos 9 passos**: igual à do CLAUDE.md (`Reminder.mc:288-316`), e o passo 1 e a dupla janela/meta são feitos antes, com leituras baratas (`ReminderService.mc:59-75`). Porém `quiet()` (`getProfile`) e `inActivity()` (`getActivityInfo`) são avaliados **antes** de `shouldRemind`, como argumentos (`:78-82`), em toda execução dentro da janela com meta aberta. Veja P2-3.
- **`getProfile`/`doNotDisturb`**: só `sleepTime`/`wakeTime` são lidos (`:144-163`), nada é gravado nem exibido, e o DND (barato) vem antes. Está correto quanto à regra.
- **`Publish.update` a cada evento temporal** (`:31-36`): 24 vezes por dia com intervalo de 60 min, inclusive fora da janela. Veja P2-1.
- **Novo registro sem `K_REG_AT`** (`Store.mc:629-633`): acontece **uma vez só**. Depois de registrar, `K_REG_AT` é gravado e as próximas aberturas não registram de novo. Desligar e religar os lembretes ou trocar o intervalo registra de novo e regrava `K_REG_AT`, e isso está correto. Ressalva em P3-7.

### Store v5
- `K_HISTORY` e `K_HIST_ML` com 30 Numbers cada: ≈ 176 B de heap cada (medido) e algumas centenas de bytes no Storage. Isso dá **≈ +0,35 KB** em relação à v0.5.0 (que tinha 7 dias de %).
- **Gravações por virada de dia** (`Store.mc:264-296`): 8 a 11 `setValue` (na v0.5.0 eram 6), entre eles os 2 arrays de 30, mais 1 `Publish`. Isso acontece uma vez por dia e é protegido por `K_HIST_DAY` (a 2ª chamada não grava; medido `turned=false`, 0 ms). Desprezível. Pequenos excessos em P3-5.

## 3. Problemas por prioridade

Nenhum problema **P1** (crítico de memória, bateria ou estabilidade) foi encontrado.

### P2-1 — Complicação publicada em todo evento temporal, quase sempre com o mesmo valor
`ReminderService.mc:31-36`, `Publish.mc:11-23`.
O background nunca muda o total. O valor publicado só muda na virada do dia sem o app aberto. Mesmo assim, cada disparo (≈ 24/dia) refaz `Gregorian.info`, faz 4–6 leituras do Storage e chama `updateComplication`, que pode acordar o mostrador inscrito (`ComplicationChangedCallback` + redesenho). Nas execuções fora da janela, que são as mais comuns (≈ 10/dia no padrão), isso **triplica** o trabalho: de 2 para 6 leituras, mais um `Gregorian.info` e uma chamada de sistema. Também se repetem leituras que `remind()` já fez (`K_DAY` até 4 vezes por execução).
**Correção sugerida**: em `onTemporalEvent`, calcular `today` uma vez e publicar só se o dia gravado não for hoje, isto é, se o dia virou sem o app (`Reminder.readNum(K_DAY, …) != today`). Opcionalmente, publicar só no 1º disparo do dia (`nowMin < intervalo`), para não repetir 0% o dia todo. Assim fica no máximo 1 publicação por dia vinda do background, sem chave nova. Passar `today`/`total`/`goal` já lidos para `remind()` em vez de reler. Validar no simulador (Simulation > Background Events) que `updateComplication` funciona no background. O `catch` vazio esconde falhas, então vale um `System.println` temporário na cópia de teste.

### P2-2 — Com os lembretes desligados, a complicação fica com o valor de ontem após a meia-noite
`Store.mc:634-636` apaga o evento temporal quando os lembretes são desligados. Sem background, só o app republica. O mostrador mostra, por exemplo, "120%" de ontem até o app ser aberto. É um efeito funcional com custo de bateria embutido em qualquer solução.
**Correção sugerida** (escolher com o comandante e o especialista): (a) aceitar e documentar na spec da complicação; ou (b) com lembretes desligados e a complicação em uso, registrar um único evento `Moment` na próxima meia-noite, no qual o background só publica 0% e se rearma (1 disparo por dia). Confirmar com o `connectiq-specialist` se `registerForTemporalEvent` pode ser chamado no background.

### P2-3 — `getProfile()` e `getActivityInfo()` chamados antes de serem necessários
`ReminderService.mc:78-82` (argumentos `quiet()` e `inActivity()`).
Em toda execução dentro da janela com meta aberta (≈ 14/dia no padrão), o background aloca o perfil do usuário (**496 B medidos**) e o `ActivityInfo`. Com o ritmo ligado (padrão), a maioria dessas execuções termina no passo 6 ("não está atrasado") ou no 7/8, então esse trabalho é descartado. Os passos 3 e 4 nunca gravam nada, então adiá-los não muda o resultado.
**Correção sugerida**: chamar `shouldRemind(..., quiet=false, inActivity=false, ...)`. Se der `DECIDE_NONE`, retornar. Só então avaliar `quiet() || inActivity()` e retornar se for verdadeiro. A função pura e os testes continuam iguais, e convém acrescentar um teste que documente a equivalência. Do mesmo modo, `K_NIGHT_DAY` só precisa ser lido se `inNight(...)` for verdadeiro.

### P2-4 — Glance relê o Storage e recalcula "Próximo" em todo `onUpdate`
`WaterGlance.mc:56-57` (`dayOf`, `todayTotal`, `goalToday`), `:78` (`imperial()` → `K_UNITS` + `getDeviceSettings`), `:114` (`schedule()`), `:122` (`K_NOTIF_ON`), `:163-166` (`Time.now`, `Time.today`, 3 leituras, `nextRemind`).
São 10–14 leituras do Storage, 2 consultas de data e um `DeviceSettings` por desenho. Com `liveUpdates` (os 5 aparelhos), o sistema chama `onUpdate` com frequência enquanto o glance está visível. O cache atual só evita montar a string. Medido no PC: 1,8 ms por desenho só no "Próximo", e 4,7 ms contra 3,1 ms por desenho entre os caminhos total = 0 e total > 0.
**Correção sugerida**: um instantâneo por minuto do relógio. Guardar `_snapMin = dia*1440 + hora*60 + min` e, enquanto o minuto não mudar, reaproveitar `total`, `goal`, `imp`, `sch`, `notifOn` e `_nextMin` sem tocar no Storage. Na troca de minuto, reler tudo uma vez. O atraso máximo para refletir uma mudança é de 1 minuto. O glance e o app não rodam ao mesmo tempo, e o background só altera `K_LAST_REMIND`, que move o "Próximo" no máximo de minuto em minuto.

### P3-1 — Código do background no glance e vice-versa
`Reminder.mc:10` anota o módulo inteiro com `(:background :glance)`. O glance leva `shouldRemind`, `inNight`, `nightRecord`, `inSleep`, `isBehind`, `shouldAskPost` e `volLeft`, que não usa. O background leva `nextRemind`, que também não usa. Em parte por isso o glance cresceu 2,9 KB e o background 1,9 KB.
**Correção sugerida**: separar em `Reminder` (comum: chaves, leituras, `schedule`, `dayOf`, `todayTotal`, `goalToday`, unidades, `paceTarget`), `ReminderDecide` `(:background)` e `GlanceNext` `(:glance)`. Ganho estimado de ≈ 1 KB em cada um. Prioridade baixa, porque a folga é de 85%.

### P3-2 — `Units.liters` carrega 2 recursos a cada chamada
`Units.mc:43, 48` (`UnitL` e `DecimalSep`). `AchievementsView.onShow` chama a função 4 vezes (`:141`, `:157`, `:159`, `:174`), o que dá 8 `loadResource` por abertura. A animação de 100 L chama mais uma vez.
**Correção sugerida**: carregar `_l` e `_sep` em `Units.init()` (2 strings curtas, < 50 B fixos), como já é feito com `_vol`/`_wt`.

### P3-3 — Pequenas alocações por desenho nas Conquistas
`AchievementsView.mc:287` (array `fonts`), `:427` (array `xs`), `:435` (`toString` por medalha), e as medições de largura em `:293-301`, `:436`, `:458-459`.
Só ocorrem ao trocar de página (sobra medida de 32 B), então o impacto é mínimo.
**Correção sugerida**: transformar `fonts` e `xs` em constantes do módulo/classe, guardar os textos `"7"`, `"30"`, `"100"`, `"365"` em constante, e escolher as fontes no primeiro desenho depois de cada `onShow` (os textos não mudam até o próximo `onShow`).

### P3-4 — AMOLED: medalhas acesas são discos cheios
`Ui.mc:110-115` (`fillCircle` com cor saturada). Com as 5 acesas: R = 8,5% da largura → 33 px no vivoactive 5/6 (5 × π·33² ≈ 17.100 px, **≈ 14% do disco da tela** de 390 px) e 35 px no fr265 (≈ 19.200 px, ≈ 14%), em `STREAK` 0xFFAA00 / `WATER` 0x00AAFF. A página é aberta pelo usuário e é transitória, mas a spec pede "pouca área acesa".
**Correção sugerida**: onde `requiresBurnInProtection` for verdadeiro, desenhar a medalha acesa como anel grosso (caneta ≈ 0,2R) na cor cheia, com o número/gota na mesma cor, ou usar um tom mais escuro no preenchimento (como `SUCCESS_RING_AMOLED`). O MIP fica como está. Combinar com o `screen-designer`/`illustrator`.

### P3-5 — Gravações supérfluas na virada do dia
`Store.mc:283` grava `K_GOAL_DAYS`, que é carregado em `:223` mas **nunca usado** na interface (a estatística usa a janela de 30 dias, `AchievementsView.mc:160`). `:293-294` regravam `K_UNDO` e `K_SMART_EXTRA` mesmo quando já estão vazios/0.
São uma vez por dia, então o custo é desprezível.
**Correção sugerida**: manter `K_GOAL_DAYS` só se houver uso previsto (está documentado como "para o futuro"). Gravar `K_UNDO`/`K_SMART_EXTRA` só se mudaram.

### P3-6 — Background: recurso de unidade carregado 2 vezes por notificação
`ReminderService.mc:121` (`progress`) e `:131` (`notify`) chamam `Reminder.volUnit(imp)`, ou seja, 2 `loadResource` iguais. No resumo noturno são 3 (`:101`).
**Correção sugerida**: carregar a unidade uma vez em `remind()`/`onActivityCompleted` e passá-la como parâmetro.

### P3-7 — `K_REG_AT`: dois casos de borda
`Store.mc:629-633`. (a) Se `registerForTemporalEvent` funcionar mas `setValue(K_REG_AT)` falhar (Storage cheio), toda abertura registra de novo e reinicia a fase do evento, o que pode atrasar lembretes. É raro. Para evitar, registrar de novo por falta de `K_REG_AT` só uma vez por sessão. (b) Se o sistema atrasar disparos (relógio ocupado, reinício), a fase real se afasta de `K_REG_AT` e o "Próximo" do glance pode errar em até um intervalo. O piso `último lembrete + I` em `nextRemind` limita o erro. Validar no relógio real.

## 4. AMOLED e cores (resumo)
- Fundo preto em todas as telas novas. O calendário, as barras e a linha tracejada acendem pouco.
- O anel da principal continua com `TRACK_AMOLED`/`SUCCESS_RING_AMOLED`. O marcador de ritmo é um traço branco de 1% da largura e 9% do raio, desprezível.
- O único ponto de atenção novo é a página de medalhas (P3-4).
- No glance não se pinta fundo, como manda o tema, e o traço azul mínimo com total 0 acende menos que a barra cinza anterior.

## 5. Resumo das correções sugeridas (ordem)
1. P2-3: adiar `quiet()`/`inActivity()` no background. Trivial, sem mudar regra.
2. P2-1: publicar a complicação no background só quando o dia virou sem o app, reaproveitando `today`/`total`/`goal`.
3. P2-4: instantâneo por minuto no glance.
4. P2-2: decidir com o comandante (documentar ou evento diário com lembretes desligados).
5. P3-x quando houver tempo; nenhuma é bloqueante para a v0.6.0.
