# Auditoria de desempenho — v1.2.0 (escolha das melodias)

Data: 2026-12-10. Auditor: `performance-auditor`. Base de comparação: HEAD `fa222a5` (v1.1.0) e `docs/audits/performance-v1.1.0.md`.
Nenhum arquivo de produção foi alterado e nada foi commitado. Medições feitas fora do projeto, em `scratchpad/perf120/`.

**Veredito:** sem problemas P1 ou P2. A v1.2.0 pode seguir quanto a memória e bateria. Os achados são todos P3 (ganhos pequenos e opcionais).

## 1. Medições

### 1.1 Como medi
- **Compilador:** SDK 9.3.0, `monkeyc.bat -f monkey.jungle -d <id> -y <chave temporária> -l 3 -w --build-stats 0`. A chave foi gerada só para a medição, em `scratchpad/perf120/k.der`, e não tem relação com a chave de desenvolvedor do usuário.
  - Árvore atual: fr255 (512 KB, `CUSTOM_TONES`), fr255s, venu445mm (sons sem melodias próprias), vivoactive6 (sem sons) e fenix7.
  - Base v1.1.0: `git archive HEAD` extraído em `scratchpad/perf120/head` e compilado do mesmo jeito (fr255, venu445mm, vivoactive6).
  - Também compilei com `-r` (release, como o pacote) e com `-O 2`.
- **Código por função:** script `scratchpad/perf120/codesz.py`. Ele lê o `pcToLineNum` do `.prg.debug.xml` das duas versões e atribui a cada função os bytes até o próximo endereço. Também comparei os `dataEntry` (classes e módulos).
- **Heap em execução (sonda):** cópia do projeto em `scratchpad/perf120/probe` com **outro app ID** (`A11D17AA…0F1200`), para não tocar no Storage do app real. A cópia não tem `WaterLogicTest.mc` e recebeu os arquivos `(:test)` `PerfProbe120.mc` e `PerfProbe120b.mc`.
  - Execução: `monkeydo <prg> fr255 /t` (5 testes, todos passaram). A sonda mede `System.getSystemStats().usedMemory` antes e depois de cada operação.
  - `ToneMenu.open` foi reproduzido sem o `pushView`, com o mesmo corpo. `ToneDelegate.onSelect` e `Feedback.play` foram chamados de verdade.
  - **Limitações.** No modo de teste o heap inclui o executor de testes, então só as **diferenças** valem. Os tempos foram medidos no PC e servem só para comparar entre si. **O "Peak" do Memory Viewer não foi lido:** o simulador estava aberto e em uso por outra verificação, e o Memory Viewer não tem saída por linha de comando. O pico abaixo é a soma das partes medidas.

### 1.2 Compilador

| Parte | v1.1.0 (fr255) | v1.2.0 (fr255 = fr255s = venu445mm = vivoactive6 = fenix7) | Δ | Limite | Uso |
|---|---|---|---|---|---|
| App, debug | 63.740 B (código 53.270 + dados 10.470) | **67.174 B** (55.696 + 11.478) | **+3.434** (+5,4%) | 512 KB (fr255/fr255s) / 768 KB (os outros 63) | 12,81% / 8,54% |
| App, release `-r` | 62.289 B | 65.649 B (fr255), 65.505 B (venu445mm), 65.247 B (vivoactive6) | +3.360 (fr255) | 512 KB | 12,52% |
| Background | 8.107 B (6.058 + 2.049) | **8.197 B** (6.058 + 2.139) | +90 B, só dados | 64 KB | 12,51% |
| Glance | 11.957 B (9.291 + 2.666) | **12.047 B** (9.291 + 2.756) | +90 B, só dados | 64 KB | 18,38% |

- **Confirmados os números do programador:** app 67,2 KB, background 8,2 KB e glance 12,0 KB. O "+3,4 KB" também confere (+3.434 B em debug).
- **Pior caso de 512 KB (fr255/fr255s):** 12,8% de uso estático. Mesmo somando o pico de heap medido nas versões anteriores (≈ 11 KB na pilha da lista Hoje) e o desta versão (abaixo), sobra mais de 85% da memória.
- **Background e glance:** **nenhuma linha de código mudou.** `Reminder.mc`, `ReminderService.mc`, `Publish.mc`, `Workouts.mc`, `WaterGlance.mc`, `WaterReminderApp.mc` e `manifest.xml` não têm diff, e o código compilado é idêntico (6.058 / 9.291 B).
  - Os +90 B de dados são a tabela de símbolos `Rez.Strings`, que vai em todos os contextos: há 16 strings a mais (17 novas, 1 removida), cerca de 5,6 B cada.
  - Não há como evitar esse custo sem deixar de criar strings. Ele é irrelevante (0,14% de 64 KB).
- **Por que os builds debug têm o mesmo tamanho nos 5 aparelhos:** sem `-r`, o compilador não remove os ramos `if (Caps.SOUNDS)` e `Caps.CUSTOM_TONES && …`. No release (`-r`, que equivale a `-O 2`), o vivoactive6 fica 402 B menor que o fr255. Mesmo assim, as classes e funções de som continuam no PRG (P3-1).

### 1.3 De onde vem o crescimento (código, fr255, debug)

| Arquivo | v1.1.0 | v1.2.0 | Δ | O que entrou |
|---|---|---|---|---|
| SoundsMenu.mc | — | 1.665 | +1.665 | `ToneMenu.open` 342, `SoundsMenu.initialize` 288, `ToneDelegate.onSelect` 277, `name` 249, `summary` 192, `onShow` 81, demais 246 |
| Feedback.mc | 840 | 1.154 | +314 | `play` 284, `silenced` 57, `tonesOff` 46, `animCue` +29; sai `tone` (−102) |
| Store.mc | 7.147 | 7.370 | +223 | migração v7 +107, `setTone` 102, `load` +39; sai `setSounds` (−37) |
| WaterLogic.mc | 3.040 | 3.234 | +194 | `toneResolve` 69, `toneDefault` 50, `soundEvent` 38, `toneList` 29, `animCues` +8 |
| SettingsMenu.mc + OptionsMenu.mc | 3.723 | 3.753 | +30 | `onShow` com o resumo de Sons; `MenuUtil.refresh` aceita índice −1 |

Os dados do app cresceram +1.008 B. Isso vem de 4 classes novas (`SoundsMenu`, `SoundsDelegate`, `ToneMenu`, `ToneDelegate`, 2 com estáticos), 16 símbolos de string, as constantes `TONE_*`/`EV_*`/`K_TONE_*` e o par `MELODY`/`MELODY_AT`.

### 1.4 Sonda (heap, fr255, diferenças em bytes)

| Operação | Medido |
|---|---|
| `Store.load` (inclui `tones` e 3× `toneResolve`), retido | 48 B. 20 cargas levaram 453 ms no PC, na mesma ordem da v1.1.0 |
| `WaterLogic.toneList(true)` (8 ids), temporário | 104 B |
| `SoundsMenu.summary()` | 112 B temporários; 50 chamadas = 31 ms no PC |
| `SoundsMenu.name()` × 50 / `Feedback.silenced()` × 50 | 16 ms / 15 ms no PC; resíduo de 48 B (sem vazamento) |
| `new SoundsMenu()` (3 itens, tons do relógio ligados) | **976 B** |
| `SoundsMenu.onShow()` | 96 B de resíduo; 20× = 32 ms no PC. Não chama `updateItem` se o rótulo não mudou, então não há redesenho extra |
| `SoundsDelegate` | 232 B |
| Menu de escolha (8 itens) + `ToneDelegate` | **1.936 B** |
| `ToneDelegate.onSelect` (troca de som) | 64 B de resíduo; grava 1 chave só quando muda (`K_TONE_GOAL` = 2 conferido) |
| `ToneDelegate.onSelect` no som já escolhido | 40 B; não grava nada |
| **Pilha Ajustes → Sons → Meta (sem o menu Ajustes)** | **3.104 B** |
| Depois de soltar a pilha | 136 B (cache de recursos, não cresce) |
| `Feedback.play` (Clássico / Fanfarra / Vitória / Sino) | 40 / 72 / 56 / 40 B de resíduo |
| Array de 6 `ToneProfile` (Vitória, o maior), temporário | **832 B**, liberado depois da chamada (resíduo de 32 B) |
| 20× `play(Sino)` seguidos | 48 B de resíduo: **sem vazamento** com prévias repetidas |
| Array literal de 36 Numbers / de 5 Numbers | 208 B / 48 B (o tamanho de `MELODY` / `MELODY_AT`) |

**Pico estimado da v1.2.0:** a pilha Principal (≈ 1,3 KB) → Ajustes (≈ 2–3 KB, não medido) → Sons (1,2 KB) → Meta (1,9 KB), mais os 0,8 KB temporários da prévia, dá **menos de 8 KB**. Fica abaixo da pilha da lista Hoje (10,7 KB, v1.1.0), que continua sendo o pior caso do app.

### 1.5 Itens verificados no código

| Item | Resultado |
|---|---|
| `ToneProfile` criado só ao tocar | **Ok.** O array de notas é montado dentro de `Feedback.play`, só para ids 10–13 e só com `Caps.CUSTOM_TONES`. É local e fica livre depois do `playTone`. Os tons do sistema (1–3) não alocam nada. |
| Timers novos | **Nenhum.** Não há `Timer` em `SoundsMenu.mc` nem no diff de `Feedback.mc`. A prévia não tem debounce nem timer. |
| Background / glance | **Sem mudança** de código (ver 1.2). O som nunca toca no background: `play` só é chamado por `animCue` e pela prévia. |
| Escritas no Storage | `setTone` grava só quando o som efetivo muda e é válido. A migração v6→v7 roda uma vez, grava só chaves ausentes e apaga `K_SOUNDS`. |
| Redesenho dos menus | Os `onShow` de Ajustes e Sons usam `MenuUtil.refresh`, que só chama `updateItem` se o rótulo mudou. A escolha atualiza 2 itens (o antigo e o novo), sem reconstruir o menu. |
| Frequência dos sons | Só no início das animações (meta uma vez por dia, recorde, medalha) e na prévia pedida pelo usuário. As melodias duram de 0,41 a 0,98 s (Fanfarra 650 ms, Gota 410, Vitória 980, Sino 900). Respeitam tons desligados e Não perturbe. |
| AMOLED | Nada novo é desenhado: os menus são `Menu2` nativos. |

## 2. Problemas por prioridade

### P1 — nenhum
### P2 — nenhum

### P3-1. O código de sons vai também para os builds que nunca o usam
- **Onde está:** nos 2 builds sem sons (vívoactive 5/6), `SoundsMenu`, `ToneMenu`, `ToneDelegate`, `Feedback.play`, `WaterLogic.tone*` e `MELODY` continuam no PRG.
- **Quanto custa:** ≈ 2,9 KB em release, porque o vivoactive6 com `-r` tem só 402 B a menos que o fr255. Nos ≈ 40 builds sem `CUSTOM_TONES`, `MELODY`/`MELODY_AT` e o laço de `ToneProfile` também sobram.
- **Peso real:** todos esses aparelhos têm 768 KB, o que dá 0,4% do limite.
- **Correção sugerida (opcional):** anotar o bloco de melodias com `(:custom_tones)` e criar um stub `(:no_custom_tones)` de `Feedback.melody()` que devolve `null`. Pode-se fazer o mesmo com `SoundsMenu` e `(:sounds)`, com um stub de `open`/`summary`, seguindo o padrão de `Caps`.
- **Recomendação:** o ganho é pequeno e aumenta a complexidade. **Só vale se a memória apertar em algum aparelho de 512 KB no futuro.**

### P3-2. `MELODY` e `MELODY_AT` podem ocupar heap durante toda a sessão
- **O que acontece:** constantes de módulo do tipo `Array` são objetos. Medi 208 + 48 B para arrays do mesmo tamanho. Se a VM os cria quando carrega o módulo `Feedback`, esses ≈ 256 B ficam no heap a sessão toda, mesmo em quem nunca escolhe uma melodia própria ou não tem `CUSTOM_TONES`.
- **Limite da medição:** não isolei esse custo no app real, porque o Memory Viewer não foi lido.
- **Correção sugerida:** se o P3-1 for feito, o problema some nos builds sem melodias. Uma alternativa que vale para todos é gerar as notas dentro de `play` com um `switch` (as 4 listas de literais só existem durante a chamada). Isso troca ≈ 250 B de heap fixo por ≈ 150 B de código.
- **Recomendação:** baixa prioridade.

### P3-3. Trabalho repetido pequeno em `onShow` e no resumo
- **O que se repete:**
  - `SoundsMenu.onShow` roda logo depois de `initialize` e recarrega os 3 nomes que acabaram de ser carregados.
  - `SoundsMenu.name` monta um array de 8 `ResourceId` a cada chamada.
  - `SettingsMenu` chama `summary()` no `initialize` e de novo no primeiro `onShow`.
  - `Feedback.silenced()` chama `System.getDeviceSettings()` duas vezes (uma direto e outra por `tonesOff`).
- **Quanto custa:** medido em 1,6 ms por `onShow` e 0,3 ms por `silenced` no PC, e no máximo ≈ 100 B temporários. Não causa redesenho, porque `refresh` compara os rótulos.
- **Correção sugerida (opcional):**
  - Em `onShow`, pular a primeira chamada com uma flag, ou guardar os 3 tons mostrados e só recarregar o nome se `Store.tones[e]` mudou.
  - Passar `name` a usar um array `static const`, ou um índice direto em `Rez.Strings` por `if`.
  - Fazer `silenced()` ler `getDeviceSettings()` uma vez e testar `tonesOn` e `doNotDisturb` no mesmo objeto.
- **Recomendação:** é só higiene, sem efeito perceptível na bateria.

### P3-4. A prévia não tem limite de repetição
- **O que acontece:** cada START ou toque no menu de escolha toca o som de novo, sem debounce. Um usuário que aperta várias vezes sobrepõe ou reinicia tons. Cada melodia aloca ≈ 0,8 KB temporários, e a sonda mostrou que eles são liberados (20 prévias seguidas deixaram 48 B).
- **Custo na bateria:** desprezível, porque a ação é explícita e dura no máximo 1 s.
- **Decisão já registrada:** o programador deixou o debounce para depois do teste real.
- **Correção sugerida (só se o teste real mostrar sobreposição ruim):** ignorar a prévia se a anterior começou há menos da duração da melodia, comparando `System.getTimer()` com um campo do `ToneDelegate`, **sem timer**.

## 3. Resumo
- **Memória:** app +3,4 KB, para 67,2 KB em debug e 65,6 KB em release. No pior aparelho (512 KB) o uso é de 12,8%. Background e glance ganham só +90 B de dados de strings, sem mudança de código. O pico de heap da tela Sons é menor que 8 KB, abaixo do pior caso já conhecido (lista Hoje).
- **Bateria:** sem timers novos e sem trabalho no background. Os sons tocam só nas comemorações e na prévia, por no máximo 1 s. As escritas no Storage acontecem só quando o som muda.
- **`ToneProfile`:** criado só na hora de tocar e liberado em seguida.
- **Pendências do relógio real:** o "Peak" do Memory Viewer com o simulador livre, e se `playTone` com `toneProfile` toca de fato (o parecer `docs/sounds-1.2.0.md` já aponta isso).

Arquivos da medição (fora do projeto): `scratchpad/perf120/build.log`, `*.stats`, `codesz.py`, `probe/source/PerfProbe120.mc`, `probe/source/PerfProbe120b.mc`, `run-fr255.txt`.
