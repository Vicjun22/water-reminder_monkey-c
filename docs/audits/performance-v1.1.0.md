# Auditoria de desempenho — v1.1.0 (lista Hoje, Quantidades, dias ativos/pausa, 2º botão, 66 aparelhos)

Data: 2026-12-10. Auditor: `performance-auditor`. Base de comparação: HEAD `0be5131` (v1.0.0) e `docs/audits/performance-v0.6.0.md`.
Nenhum arquivo do projeto foi alterado e nada foi commitado. Todas as medições foram feitas fora do projeto, em `scratchpad/perf110/`.

## 1. Medições

### 1.1 Como medi
- **Compilador**: SDK 9.3.0, `monkeyc.bat -f monkey.jungle -d <id> -y <developer_key> -l 3 -w --build-stats 0`. A árvore atual foi compilada para fr255s, fr255, venu445mm (454 px) e fenix9pro51mm (466 px), sem avisos. A v1.0.0 foi compilada do mesmo jeito a partir de um `git archive HEAD` extraído na pasta temporária (fr255).
- **Crescimento por arquivo e função**: um script lê o `pcToLineNum` do `.prg.debug.xml` das duas versões, ordena os endereços e atribui a cada função o tamanho até o próximo endereço. A soma bate com o "Code" do compilador (52.502 B contra 52.524 B).
- **Limites**: `appTypes[].memoryLimit` e `launcherIcon` em `%APPDATA%/Garmin/ConnectIQ/Devices/<id>/compiler.json`, e área do glance em `simulator.json`, nos 66 ids.
- **Heap em execução (sonda)**: cópia do projeto em `scratchpad/perf110/probe` com **outro app ID** (`A11D17AA…F110`, para não tocar no Storage do app real no simulador), sem os testes do projeto e com o arquivo `(:test)` `PerfProbe110.mc`. Rodei `monkeydo <prg> <id> /t` no fr255s e no fr255, uma execução por aparelho, porque o simulador estava em uso por um tester. A sonda grava um Storage realista (esquema v6 sem migração, lista Hoje com 30 registros + 400 ml "Antes", 6 quantidades personalizadas, históricos de 30 dias, `K_REG_AT`, `K_LAST_REMIND`) e mede `System.getSystemStats().usedMemory` antes e depois de cada operação. O fr255 passou os 6 testes. No fr255s, 5 passaram e 1 deu erro: a sonda reproduziu o problema P1-1.
  - Limitação: no modo de teste o heap é de 8 MB e inclui o executor de testes, então só as **diferenças** valem. Os tempos são do PC, não do relógio, e servem só para comparar entre si.
  - **O "Peak" do Memory Viewer não foi lido.** O simulador estava sendo usado pelo tester, e o Memory Viewer não tem saída por linha de comando. O pico abaixo é a soma das partes medidas.

### 1.2 Compilador (debug, código + dados estáticos)

| Parte | v1.0.0 (fr255) | v1.1.0 (fr255s, fr255, venu445mm, fenix9pro51mm) | Δ | Limite | Uso |
|---|---|---|---|---|---|
| App | 53.505 B (código 44.692 + dados 8.813) | **62.827 B** (52.524 + 10.303) | +9.322 (+17%) | 512 KB (fr255, fr255s) / 768 KB (os outros 64) | 11,98% / 7,99% |
| Background | 6.983 B (5.257 + 1.726) | **8.059 B** (6.037 + 2.022) | +1.076 (+15%) | 64 KB | 12,30% |
| Glance | 9.977 B (7.776 + 2.201) | **11.814 B** (9.220 + 2.594) | +1.837 (+18%) | 64 KB | 18,03% |

Os números do programador (62.827 / 8.059 / 11.814 B) estão **confirmados**. Os valores são iguais nos quatro aparelhos compilados. Só fr255 e fr255s têm 512 KB. Os outros 64 ids têm 768 KB, e todos têm 64 KB para background e glance.

### 1.3 De onde vem o crescimento (código, por arquivo)

| Arquivo | v1.0.0 | v1.1.0 | Δ | O que entrou |
|---|---|---|---|---|
| QuickMenu.mc | — | 1.524 | +1.524 | Ajustes → Quantidades (menu, ações, `addStart`, redefinir) |
| TodayLog.mc | — | 1.255 | +1.255 | lista Hoje, confirmação e apagar |
| NotifMenu.mc | 2.268 | 3.442 | +1.174 | Pausar hoje, Dias ativos (`daysLabel`, `firstDay`, `dayName`, `DaysDelegate`) |
| Store.mc | 5.969 | 7.040 | +1.071 | `deleteEntry`, quantidades, pausa/dias, migração v6 |
| WaterGlance.mc | 2.499 | 3.163 | +664 | "Pausado hoje", dia no "Próximo", título que não corta, `valueFont` |
| Reminder.mc | 2.104 | 2.747 | +643 | `quick`/`cleanQuick`/`smallCup` (473 B), dias/pausa, `nextRemind` de 7 dias |
| OptionsMenu.mc | 1.232 | 1.830 | +598 | item Pausar hoje (`MenuUtil.syncPause`) |
| GoalPickerView.mc | 3.023 | 3.430 | +407 | modo `PICK_QUICK`, regra de altura para 218 px |
| WaterLogic.mc | 2.751 | 3.065 | +314 | codificação do registro (`logEntry`, `cleanLog`, `logFromUndo`…) |
| Outros | | | +329 | Settings +174, ReminderService +137, Achievements +57, Ui +40 |
| Removidos | | | −226 | `Units.quickMl`, `Feedback.undoFromMenu`, ajustes no AddWater |

- **Dados do app (+1.490 B)**: 8 classes novas (`TodayLogMenu`, `TodayLogDelegate`, `LogDeleteDelegate`, `QuickMenu`, `QuickDelegate`, `QuickActionDelegate`, `QuickResetDelegate`, `DaysDelegate`), cerca de 20 símbolos de string novos, as constantes `QUICK_ML`/`QUICK_OZ` e as chaves 40–43. Os idiomas novos (deu/fre/ita) **não** aumentam a memória: só o idioma do relógio é carregado.
- **Background (+1.076 B)**: o módulo `Reminder` inteiro é `(:background :glance)`, então tudo o que entrou nele (+643 B) vai para o background, mais o `button()`/passo 1b do `ReminderService` (+137 B) e +296 B de dados (constantes, `QUICK_*`, símbolos).
- **Glance (+1.837 B)**: +664 B da própria view, +643 B do `Reminder`, +393 B de dados (`AppNameShort` e `GlancePaused` com escopo glance, `QUICK_*`). Dentro do glance há **≈ 1,1 KB de código que ele nunca chama** (`cleanQuick` 258, `quick` 131, `smallCup` 84, `shouldRemind` 171, `inSleep` 68, `inNight` 63, `volLeft` 64, `nightRecord` 55, `isRecent` 46, `shouldAskPost` 35, `dayOn` 33, `bottle` 29, `isNewRecord` 27). No background há ≈ 0,37 KB que ele nunca chama (`nextRemind` 207, `fireAt` 96, `paceAt` 66). Veja P3-1.

### 1.4 Sonda (heap, diferenças em bytes; fr255s e fr255 deram os mesmos números)

| Operação | Medido |
|---|---|
| `Store.load` com `K_LOG` vazio, retido | 16–48 B; 10 cargas: 94–109 ms (PC) |
| `Store.load` com `K_LOG` de 30, array `Store.log` | **200 B** (o anterior, liberado, tinha 152 B); 10 cargas: 93–110 ms (PC), **sem diferença mensurável** em relação ao vazio |
| `Storage.getValue(K_LOG)` de 30 registros (temporário) | 224 B |
| `cleanLog`, caso normal / pior caso (soma > total, 30 `slice`) | 1,5 ms / 3,1 ms por chamada (PC); pior caso só com dado corrompido |
| `new TodayLogMenu()` com 30 registros + "Antes" (31 itens) | **6.896 B** (≈ 222 B por item) |
| `new TodayLogMenu()` com 1 registro | 608 B |
| Delegate + `Confirmation` + `LogDeleteDelegate` | 536 B |
| 10 × `build(5)` (reconstrução completa) | 6,3 ms por reconstrução (PC), sobra de 56 B: **sem vazamento** |
| Apagar 1 registro + reconstruir | 3,1 ms (PC); −96 B |
| Depois de soltar a lista | 488 B (cache de recurso/fonte, não cresce) |
| **Pilha da lista Hoje**: Principal → Adicionar → Hoje (31) → Confirmação | Principal 1.344 + Adicionar 2.392 + Hoje 6.680 + Confirmação 320 = **10.736 B** |
| `new AddWaterMenu()` (favorita + 6 quantidades + Personalizado + Hoje) | 2.312 B |
| `new QuickMenu()` com 6 personalizadas / com a lista padrão | 1.664 B / 1.424 B |
| 10 × `QuickMenu.build` | 3,1 ms cada (PC), sobra de 56 B |
| Menu de ação (Alterar/Remover) + picker `PICK_QUICK` | 1.152 B |
| `QuickMenu.addStart` | 1,6 ms (PC) |
| Menu de dias (7 itens em `CheckboxMenu`, nomes do `Gregorian`) | 2.624 B, < 1 ms |
| `Menu2` + `CheckboxMenuItem` (como em `NotifDelegate.openDaysMenu`) | **lança exceção**: "CheckboxMenuItem can only be added to CheckboxMenu" (P1-1) |
| `NotifMenu` / `OptionsMenu` (com Pausar) / `SettingsMenu` | 2.304 / 1.320 / 2.168 B |
| 20 × `MainView.onUpdate` | 16 ms no total (PC), sobra de 56 B |
| Glance 176×93 (fr255) e 140×79 (fr255s): view + 1º desenho | ≤ 632 B (inclui cache de fonte) |
| Glance: 60 × `onUpdate` no mesmo minuto (cache) | **0–16 ms no total** (≤ 0,27 ms cada) nos 4 casos (total > 0, total = 0, pausado, próximo em 6 dias) |
| Glance: view nova + instantâneo (troca de minuto) | 3,9–7 ms cada (PC) |
| 500 × `nextRemind`, todos os dias / máscara vazia (8 voltas) | 0–15 ms / 16–31 ms no total: **≈ 0,03–0,06 ms cada** |
| Carga útil da notificação: 1 botão / 2 botões | 280 B / **488 B** (+208 B) |
| 20 × (imperial + unidade + `bottle` + `quick` + `smallCup` + 2 dicionários) | 1,6–2,4 ms cada (PC) |
| 100 × `dayOn` (passo 1b: 2 leituras) | < 1 ms no total |
| `quick()` com `K_QUICK` hostil de 40 itens | 2,4 ms (PC), sobra de 80 B; o laço para em 30 |

### 1.5 Pico estimado
- **App no fr255s / fr255 (512 KB), pior caso Principal → Adicionar → Hoje (31 itens) → Confirmação**: estático 62,8 KB + `Store` (escalares ≈ 1 KB, 2 históricos ≈ 0,35 KB, `log` 0,2 KB) + pilha medida 10,7 KB + caches de fonte/recurso ≈ 1 KB. Total de **≈ 76 KB, cerca de 15% de 512 KB**. O caminho Ajustes → Quantidades → ação → picker soma ≈ 2,2 + 1,7 + 1,2 KB, abaixo da lista Hoje. Sem risco.
- **Background**: 8,1 KB + `getProfile` 0,5 KB + 2 botões 0,5 KB + `ActivityInfo` e strings (< 1 KB). Total de **≈ 10–11 KB, cerca de 16% de 64 KB**.
- **Glance**: 11,8 KB + view 0,6 KB + temporários do instantâneo (< 0,3 KB). Total de **≈ 12,7 KB, cerca de 20% de 64 KB**.
- **Pendente (`tester`, quando o simulador estiver livre)**: ler o "Peak" no Memory Viewer (File > View Memory) no fr255s com a lista Hoje com 30 registros aberta e a confirmação de apagar, e no menu Quantidades → Alterar (picker), e registrar aqui. O Menu2 é desenhado pelo sistema, e a parte que ele aloca durante o desenho não aparece na sonda.

## 2. Verificação dos pontos pedidos

### Lista Hoje (Menu2 com 30–31 itens) no fr255s/fr255
- **6,9 KB para 31 itens**, 10,7 KB para a pilha inteira. Isso dá ≈ 2% de 512 KB. Os textos (`Units.vol`, hora) são montados uma vez por construção, nunca por desenho, como diz a spec 12.
- Cada exclusão reconstrói a lista inteira (apaga e recria os 31 `MenuItem`) em ≈ 3 ms de PC, sem sobra. É aceitável. Melhoria opcional em P3-3.
- `LOG_MAX = 30` limita o crescimento. O que passa disso vira "Antes", então a memória não cresce com o uso.

### Menu Quantidades
- 1,4–1,7 KB. O `build` só roda ao abrir e quando o `focusMl` sinaliza uma mudança (`onShow`), e não deixa sobra. `Store.quick()` relê e valida `K_QUICK` em cada chamada (`build`, `addStart`, `QuickDelegate.onSelect`, `QuickActionDelegate`, `setQuick`). São leituras pequenas em resposta a um toque. Não vale cache.

### Background: passo 1b e segundo botão
- **Passo 1b** (`ReminderService.mc:74`): 2 leituras do Storage (`K_NOTIF_DAYS`, `K_PAUSE_DAY`) e aritmética, em menos de 0,01 ms. Fica antes da janela e da meta. Em dia pausado ou inativo, a execução termina ali sem gravar nada, como manda o CLAUDE.md.
- **Custo residual**: em dia pausado ou inativo, o evento temporal **continua acordando o background** a cada intervalo (≈ 24 vezes por dia com 60 min). Cada disparo ainda faz `dayOf` (Gregorian) e 3–5 leituras em `onTemporalEvent` (`K_DAY`, total, meta) antes de `remind()`. O custo por disparo é o mesmo de qualquer disparo fora da janela, que já é o caso mais comum. Não é regressão. Veja P3-4.
- **Segundo botão** (`notify`, `:137-152`): +208 B na carga útil e mais um `quick()` + `cleanQuick` + `smallCup` (≈ 1 ms de PC), **só quando uma notificação é mostrada** (algumas vezes por dia). Desprezível.
- `onActivityCompleted` (`:50-64`): `quiet()` (aloca o perfil, ≈ 0,5 KB) é chamado **antes** das leituras baratas `K_NOTIF_ON` e `dayOn`. Com lembretes desligados ou dia pausado, o perfil é lido à toa a cada treino. Veja P3-2.

### Glance: `nextRemind` até 7 dias e cache por minuto
- **O cache por minuto foi mantido** (`WaterGlance.mc:54-58`, `_snap = now / 60`). Medido: 60 desenhos no mesmo minuto custam 0–16 ms no total. Sem o cache, um instantâneo custa 4–7 ms.
- `nextRemind` agora tem forma fechada por dia e no máximo 8 voltas (`k = 0..7`). Nada de laço por intervalo. No pior caso (máscara vazia) leva ≈ 0,06 ms. O instantâneo leu 2 chaves a mais (`K_PAUSE_DAY`, `K_NOTIF_DAYS`) e faz 1 `Gregorian.info(FORMAT_MEDIUM)` por minuto, o que é desprezível.
- O `fitTitle` roda uma vez por view (`_titleDone`).

### `Store.load` com `K_LOG`
- +200 B fixos de heap com 30 registros (eram ≤ 5 números na pilha de desfazer). O tempo de carga não muda de forma mensurável (≈ 10 ms de PC com ou sem a lista). O `cleanLog` é O(n) no caso normal. O pior caso, com O(n²) `slice`, só acontece com dado corrompido (soma > total), e a ordem de gravação (lista antes do total ao apagar, total antes da lista ao somar) impede isso no uso normal. Melhoria opcional em P3-5.
- A migração v5 → v6 roda uma vez (`deleteValue(K_UNDO)` e `K_LOG` só se ausente). Custo desprezível.

### Pastas de ícone por tamanho
- **Nenhum custo em execução.** Nenhum código carrega `Rez.Drawables.*` (o ícone de lançamento e o da complicação são lidos pelo sistema). Cada `.prg` leva só o ícone do seu tamanho: o PRG cresce ≈ 9 KB no venu445mm (65 px) em relação ao fr255 (40 px), mas o PRG não é RAM do app.
- Conferi os 66 ids: o `resources-iconNN` de cada um bate com o `launcherIcon` do `compiler.json`.
- **Pastas sem uso**: `resources-icon52/`, `resources-icon61/` e `resources-icon62/` não são referenciadas no `monkey.jungle`. Não custam nada em execução nem no PRG, mas são lixo no repositório (P3-6).

### Aparelhos de 454/466 px
- **Traços**: tudo é proporcional. Anel = 7% do raio (16 px em 466 px), marcador de ritmo = `pct(w, 0.011)` = 5 px, mínimo de 2 px no AMOLED e 3 px no MIP. A área acesa do anel continua em ≈ 13% do disco em qualquer resolução, igual à v0.6.0. O marcador acende ≈ 100 px. Sem achado.
- **Fontes**: são as do sistema, então não há bitmap de fonte do app. A troca `FONT_NUMBER_MEDIUM → MILD` usa `Ui.ink` (`getFontAscent − getFontDescent`), que custa 4 chamadas nativas por desenho da principal e 1 por desenho do picker (P3-7, desprezível).
- **Glance** de 359×130 (fenix9pro51mm) e 318×150 (venu445mm): mesmo caminho do cache. A medição de largura do título roda uma vez.

### AMOLED
- As telas novas (lista Hoje, Quantidades, Dias) são Menu2 nativos, e o tema do sistema cuida delas. O glance "pausado" desenha só 2 barras finas. Sem área acesa nova relevante.

## 3. Problemas por prioridade

### P1-1 — "Dias ativos" derruba o app (exceção ao abrir o submenu)
`NotifMenu.mc:202-212` (`NotifDelegate.openDaysMenu`).
O menu é criado com `new WatchUi.Menu2(...)`, e o código adiciona a ele `WatchUi.CheckboxMenuItem`. No simulador (SDK 9.3, fr255s), essa combinação lança **"CheckboxMenuItem can only be added to CheckboxMenu"**. A sonda reproduziu as mesmas chamadas e, sem `try`, o teste terminou com "Unhandled Exception". No app real isso fecha o app ao tocar em Lembretes → Dias ativos, em todos os aparelhos. Não é custo de memória, mas é um problema de estabilidade e entra aqui por ter sido encontrado na medição.
**Correção sugerida**: trocar só a construção para
```monkeyc
var menu = new WatchUi.CheckboxMenu({ :title => Rez.Strings.NotifDays });
```
O `DaysDelegate` (`Menu2InputDelegate`, `item instanceof CheckboxMenuItem`, `setChecked(true)` na recusa) continua válido. Com o `CheckboxMenu`, a sonda mediu 2,6 KB e menos de 1 ms para montar os 7 itens. O `tester` deve navegar Lembretes → Dias ativos (marcar, desmarcar, tentar desmarcar o último) nos dois tipos de aparelho. Convém também um teste de navegação no roteiro, porque os 42 testes unitários não exercitam a construção de menus.

### P2
Nenhum problema P2 novo. Os P2 da v0.6.0 (P2-1, P2-3, P2-4) seguem corrigidos no código atual: publicação só na virada sem o app (`ReminderService.mc:41`), `quiet()`/`inActivity()` só depois de `shouldRemind` (`:92`), e o instantâneo por minuto no glance.

### P3-1 — Código do background no glance e vice-versa (P3-1 da v0.6.0, maior agora)
`Reminder.mc:10` (`(:background :glance)` no módulo inteiro). O glance carrega ≈ 1,1 KB que nunca chama, 473 B deles novos (`quick`, `cleanQuick`, `smallCup`), mais as constantes `QUICK_ML`/`QUICK_OZ`. O background carrega ≈ 0,37 KB do glance (`nextRemind`, `fireAt`, `paceAt`).
**Correção sugerida**: mover `quick`/`cleanQuick`/`smallCup`/`QUICK_*` e as funções de decisão (`shouldRemind`, `inNight`, `nightRecord`, `inSleep`, `isRecent`, `shouldAskPost`, `volLeft`, `dayOn`) para um módulo `(:background)` (`ReminderDecide`), e `nextRemind`/`fireAt` para um `(:glance)`. Ganho de ≈ 1,2 KB no glance e ≈ 0,4 KB no background. A folga é de mais de 80%, então isso não bloqueia nada. O ponto de decisão da unidade (`imperial`) e as leituras ficam no módulo comum.

### P3-2 — `onActivityCompleted` lê o perfil antes das checagens baratas
`ReminderService.mc:52-58`. `quiet()` (`getProfile`, ≈ 0,5 KB) é avaliado antes de `K_NOTIF_ON`, `dayOn(today)` e `Workouts.lastDuration`. Com lembretes desligados ou dia pausado/inativo, o perfil é lido à toa a cada fim de treino.
**Correção sugerida**: testar primeiro `readBool(K_NOTIF_ON) && dayOn(today)` e sair se for falso. Depois testar `quiet()`, e só então `Workouts.lastDuration`. O resultado não muda, porque nenhum desses passos grava nada. É raro (um por treino), por isso P3.

### P3-3 — Apagar um registro reconstrói a lista inteira
`TodayLog.mc:44-69`, chamado por `LogDeleteDelegate.onResponse`. Cada exclusão faz 31 `deleteItem` + 31 `new MenuItem` + 31 `Units.vol`/`time` (≈ 3 ms de PC, sem sobra).
**Correção sugerida** (opcional): `deleteItem(index)` só do item apagado, depois atualizar ou acrescentar o item "Antes" (`updateItem`) e mover o foco. A reconstrução completa só seria necessária na virada do dia (que já fecha a lista). O ganho é só de tempo de CPU num caminho raro, então pode ficar como está.

### P3-4 — Dia pausado/inativo ainda acorda o background a cada intervalo
O evento temporal recorrente continua ativo. Cada disparo termina no passo 1b, mas antes paga `Time.now`, `dayOf` (Gregorian) e 3–5 leituras em `onTemporalEvent`. Isso dá ≈ 24 execuções inúteis por dia pausado com intervalo de 60 min, o mesmo custo de um dia com a meta batida.
**Correção sugerida**: nenhuma mudança agora. Desregistrar o evento exigiria reabrir o app para religar no dia seguinte, o que quebraria a regra "nunca depender do app aberto". Como microajuste, em `onTemporalEvent` dá para ler `K_NOTIF_ON` e fazer o passo 1b **antes** de `todayTotal`/`goalToday` e retornar cedo quando `stored == today` (a complicação só precisa do total quando o dia virou). Isso economiza 3–4 leituras por disparo inútil.

### P3-5 — `cleanLog` com O(n²) `slice` no caso corrompido
`WaterLogic.mc` (`cleanLog`, laço `while (logSum(out) > total) out = out.slice(1, null)`). Com soma > total, refaz a soma e copia o array até 30 vezes (3 ms de PC). Só acontece com dado inválido.
**Correção sugerida**: percorrer do fim para o começo somando e cortar uma vez (`out.slice(i, null)`) no primeiro índice em que a soma restante cabe no total. Mesmo resultado, O(n).

### P3-6 — Pastas de ícone sem uso
`resources-icon52/`, `resources-icon61/` e `resources-icon62/` não aparecem no `monkey.jungle` e nenhum aparelho do `manifest.xml` usa esses tamanhos (conferido nos 66 `compiler.json`). Não têm custo em execução nem no PRG.
**Correção sugerida**: apagar, ou citar em `docs/extending.md` como reserva para aparelhos futuros.

### P3-7 — `Ui.ink` recalculado em todo desenho
`MainView.mc:462-463` (2 fontes, 4 chamadas nativas por `onUpdate`) e `GoalPickerView.mc:320` (1 por desenho, inclusive na repetição de segurar UP/DOWN).
**Correção sugerida**: as alturas de fonte não mudam durante a vida da view. Calcular a decisão de altura (`numFont` permitido pela altura) uma vez no `onLayout`/primeiro `onUpdate` e guardar num campo. Só a regra de largura depende do texto.

### Pendências da v0.6.0 que continuam valendo (sem mudança)
- P3-3 da v0.6.0 (pequenas alocações por desenho nas Conquistas) e P3-5 (gravações supérfluas de `K_GOAL_DAYS`/`K_SMART_EXTRA` na virada): o código não mudou e o impacto continua desprezível.

## 4. Resumo das correções sugeridas (ordem)
1. **P1-1**: `CheckboxMenu` em Dias ativos, antes de enviar a v1.1.0. Depois, teste de navegação pelo `tester`.
2. P3-2 e o microajuste de P3-4: reordenar checagens baratas no background. Trivial, sem mudar regra.
3. P3-1: separar o `Reminder` por contexto quando houver tempo (≈ 1,2 KB no glance).
4. P3-3, P3-5, P3-6 e P3-7: opcionais.
5. Pendente: "Peak" do Memory Viewer no fr255s com a lista Hoje cheia + confirmação e com Quantidades → picker, quando o simulador estiver livre.

Arquivos da medição (fora do projeto): `scratchpad/perf110/probe/source/PerfProbe110.mc`, `scratchpad/perf110/run-fr255s.txt`, `scratchpad/perf110/run-fr255.txt`, `scratchpad/perf110/codesz.py`.
