# Auditoria de desempenho — Etapa 2 (v0.2.0)

Data: 2026-12-09. Auditor: `performance-auditor`. Nenhum arquivo de produção foi alterado.

## 1. Medições

### Como medi
- SDK 9.3.0 (`connectiq-sdk-win-9.3.0-2026-10-20-95888f262`), chave `c:\Garmin\connectiq-sdk-manager-windows\developer_key`.
- Comando (saída numa pasta temporária, fora de `bin/` do projeto):
  `monkeyc.bat -f monkey.jungle -d <aparelho> -o <scratch>\WR-<aparelho>.prg -y developer_key -l 3 -w [-r] [-O 3z] --build-stats 0`
- Limites lidos de `%APPDATA%\Garmin\ConnectIQ\Devices\<aparelho>\compiler.json` (`appTypes[].memoryLimit`).
- Os 4 builds compilaram sem avisos com `-l 3 -w`.

### Resultado do compilador (memória estática: código + dados)

| Aparelho | Build | Foreground | % do limite | Background | % de 64 KB | PRG |
|---|---|---|---|---|---|---|
| fr255 | debug | 25.567 B (código 20.760 + dados 4.807) | 4,88% de 524.288 | 2.350 B | 3,59% | 151.916 B |
| fr255 | release `-r` | 25.097 B | 4,79% | 2.295 B (código 1.436 + dados 859) | 3,50% | 34.588 B |
| fr255 | release `-r -O 3z` | 25.093 B | 4,79% | 2.295 B | 3,50% | — |
| vivoactive6 | debug | 25.567 B | 3,25% de 786.432 | 2.350 B | 3,59% | 157.228 B |
| vivoactive6 | release `-r` | 24.935 B | 3,17% | 2.295 B | 3,50% | 39.740 B |
| vivoactive6 | release `-r -O 3z` | 24.931 B | 3,17% | 2.295 B | 3,50% | — |

Limites do `compiler.json`: fr255 watchApp 524.288 / background 65.536 / glance 65.536; vivoactive6 watchApp 786.432 / background 65.536 / glance 65.536.

- **Glance**: não medido porque não existe. O app não tem `getGlanceView` nem código `(:glance)`. Quando o glance for feito, medir de novo contra 64 KB.
- **Background**: só entram `WaterReminderApp`, `ReminderService`, `Reminder` e as 2 strings com `scope="background"` (ReminderTitle, ReminderBody). Os dados ocupam 859 B. O isolamento está correto.
- `-O 3z` quase não reduz (−4 B). O código já é compacto.

### O que não medi
- **Pico de memória em execução (Memory Viewer do simulador)**: não medi. O Memory Viewer é uma janela do simulador e não tem saída por linha de comando, então não consegui ler o pico daqui. O número acima é só o tamanho estático (código + dados carregados). O heap em execução (Menu2 com 8 itens, strings, arrays de pontos da chama) soma a isso. Pela estrutura do código, o heap deve ficar em poucas dezenas de KB, mas é uma **estimativa**. Pedido ao `tester`: abrir o Memory Viewer (File > View Memory) no fr255 e no vivoactive6, passar por Principal → Adicionar → Personalizado → animação dupla (meta + recorde) → Opções → Conquistas → Ajustes → Lembretes, e anotar o "Peak" do app. No background, disparar o evento com Simulation > Background Events e anotar o pico.
- **Pixels acesos no AMOLED**: não tirei captura de tela. A seção 4 usa cálculo geométrico a partir do código.

## 2. Timer, animações e redesenho (MainView)

Só existe um `Timer.Timer` (`MainView.mc:52`), reaproveitado para segurar START, aviso e animação. Nenhuma outra tela tem timer (GoalPicker, Conquistas e os menus não têm).

Conferi se o timer para de fato:
- **Aviso** (`showNotice`, `MainView.mc:231-237`): timer de disparo único de 2 s. Ao disparar, cai no `else` de `onTimer` (`:225-228`), limpa o aviso, redesenha uma vez e não rearma. **Para.**
- **Segurar START**: disparo único de 1 s e depois 2 s. `holdRelease` para o timer nas fases PRESSED/PREVIEW (`:135-137`). Depois do atalho, segue o caminho do aviso ou da animação. **Para.**
- **Animação**: timer repetitivo de 200 ms só nos quadros 1 a 5 (`:192`). No quadro 5 vira disparo único (pausa de 1,0/1,5/2,0 s, `:203-208`). Na pausa final, `nextAnim` com a fila vazia não rearma (`:176-180`). **Para.**
- `onHide` (`:79-85`) e `stopAnim` (`:155-162`) param o timer e limpam o estado.

Redesenhos por evento:

| Evento | `requestUpdate` | Duração |
|---|---|---|
| Atalho +500 com aviso | 2 | 2 s |
| Prévia de segurar START | 1 (+1 se soltar entre 1 e 3 s) | — |
| Animação de meta ou recorde sozinha | 7 (início, quadros 2 a 5, quadro parado, fim) | ~3,0 s |
| Animação dupla (meta + recorde) | 13 | ~4,5 s |
| GoalPicker | 1 por passo, só se o valor mudar (`GoalPickerView.mc:86-92`) | — |

Conclusão: o redesenho acompanha o princípio do CLAUDE.md. Não há redesenho periódico, e com a tela parada nada roda.

## 3. Background (ReminderService / Reminder)

- Há um único evento temporal recorrente (`Duration` = intervalo). `Store.syncReminder` (`Store.mc:307-324`) só registra de novo se o estado ligado/desligado ou o intervalo mudar. Isso está correto.
- `onTemporalEvent` sempre termina com `Background.exit(null)` (`ReminderService.mc:26`), inclusive depois de uma exceção. Isso está correto.
- Frequência: no padrão de 60 min são **24 disparos por dia**. No personalizado de 30 min são 48. A janela padrão vai de 8h às 22h (14 h), então cerca de 10 dos 24 disparos caem fora dela e não fazem nada útil. Depois que a meta é batida, todos os disparos seguintes do dia também são inúteis.
- Trabalho por disparo: todos os argumentos de `shouldRemind` são calculados **antes** da checagem da janela (`ReminderService.mc:35-45`). Isso dá de 6 a 10 leituras de Storage (`K_NOTIF_ON`, `schedule()` com 1 a 4 leituras, goal, day, total, lastLog, lastRemind), mais `Gregorian.info`, `getClockTime` e `getActivityInfo`, mesmo às 3h da manhã. A string `ReminderBody` só é carregada quando há notificação. Isso está correto.

## 4. AMOLED (fr265, vívoactive 5/6)

Fundo preto em todas as telas (`Ui.BG = 0x000000`). Cálculo da área do anel em `drawRing` (`MainView.mc:315-335`):

| Tela | r | Traço | Área do anel | % do círculo da tela |
|---|---|---|---|---|
| 390×390 | 195 | 14 px | ~16.360 px | ~13,7% |
| 416×416 | 208 | 15 px | ~18.750 px | ~13,8% |

O trilho (`TRACK 0x555555`) acende o círculo inteiro **sempre**, mesmo com 0 ml. Os textos usam cores médias (`TEXT_2 0xAAAAAA`) ou fortes (`WATER`, `SUCCESS`), e o número do total é branco. No fim da animação o anel fica cheio em `SUCCESS 0x00FF55` (verde brilhante), mas só por cerca de 3 s.

## 5. Problemas por prioridade

Não encontrei nada crítico. A memória está com folga de mais de 95% no fr255 e o timer para corretamente.

### P2 — médio (bateria do background)
1. **Background lê tudo antes de checar a janela.** Em `ReminderService.mc:35-45`, as leituras de goal/day/total/lastLog/lastRemind e `inActivity()` são feitas em todo disparo, inclusive à noite.
   *Correção:* checar primeiro `nowMin` contra `sch[0]`/`sch[1]` e retornar. Depois ler goal/total e retornar se `total >= goal`. Só então ler lastLog/lastRemind/activity. Dá para manter `shouldRemind` como função pura para os testes e fazer só as saídas antecipadas em `remind()`.
2. **Cerca de 40% dos disparos ficam fora da janela** (`Store.mc:313-317`, evento `Duration` 24 h por dia).
   *Correção (validar com `connectiq-specialist`):* quando o disparo cair fora da janela, ou com a meta já batida, registrar no próprio background um evento único (`Moment`) para o início da próxima janela. No primeiro disparo dentro da janela, voltar ao `Duration`. `syncReminder` já registra de novo quando o evento não é `Duration`, então o app se corrige ao abrir. É preciso confirmar se `registerForTemporalEvent` é permitido no contexto de background nos 5 aparelhos e a regra dos 5 min.

### P3 — baixo
3. **Trilho do anel sempre aceso no AMOLED** (`MainView.mc:327-328`, `Ui.mc:11`). Cerca de 13% do círculo fica aceso em cinza o tempo todo.
   *Correção:* nos AMOLED, usar trilho mais escuro (ex.: `0x333333`) ou mais fino, via constante por build (anotação no `monkey.jungle`, como já é feito em `Caps`). No MIP manter `0x555555`, que é um dos 4 níveis da paleta de 64 cores.
4. **Strings carregadas dentro de `onUpdate` em Conquistas** (`AchievementsView.mc:28, 30, 39, 49`): são 4 `loadResource` a cada redesenho.
   *Correção:* carregar em `initialize` e guardar em campos, como já faz a `MainView`.
5. **`MainView.onUpdate` recalcula dados a cada redesenho** (`MainView.mc:263-264, 278, 295`): `Store.currentStreak()` chama `Gregorian.info`, além de `Lang.format` e 2 concatenações. Na animação dupla isso se repete até 13 vezes.
   *Correção:* calcular `days`, `"/ N ml"` e `"P% ..."` num `refreshTexts()` chamado em `onShow`, depois de adicionar e no fim da animação. O `onUpdate` só desenha.
6. **Aviso que fica velho ao apertar START** (`MainView.mc:126`): `holdStart` zera `_notice` sem `requestUpdate`. O texto antigo continua na tela até o próximo redesenho. Isso afeta a imagem, não o consumo.
   *Correção:* chamar `requestUpdate()` se `_notice` não era nulo.

### P4 — mínimo (higiene)
7. **Rótulos das Opções calculados 2 vezes ao abrir** (`OptionsMenu.mc:19-23` e `:28-33`): 6 `loadResource` e 2 `Gregorian.info`.
   *Correção:* não chamar `refreshItem` no primeiro `onShow` (usar uma flag), ou criar os itens com sub-rótulo `null` e preencher só em `onShow`.
8. **`Store.room()` chamado 2 vezes** em `MainView.mc:91` e `AddWaterMenu.mc:14`, cada uma com `refreshDay` e `Gregorian.info`.
   *Correção:* passar `room` como parâmetro para `AddWaterMenu.open(room)`.
9. **`NotifFmt` carrega AM/PM e unidades a cada chamada** (`NotifMenu.mc:25, 39, 41, 51`). `openModeMenu` faz até 6 carregamentos.
   *Correção:* carregar uma vez por menu aberto. O custo é baixo, a correção é opcional.
10. **Alocação por quadro na animação de recorde**: `Ui.drawFlame` cria 2 arrays de 11 pontos (`Ui.mc:82-97`) e `drawRecord` calcula `cos`/`sin` até 8 vezes por quadro (`MainView.mc:403-406`).
    *Correção:* tabela constante com os 8 pares (cos, sin). A alocação da chama é aceitável em cerca de 6 quadros.
11. **Gravações em Storage**: `evaluateGoal` faz 6 `setValue` (`Store.mc:175-180`) e `resetStreak` faz 5 (`:232-236`). Só acontecem em ação do usuário, uma vez por dia no máximo. Aceitável. Se a Etapa 3 adicionar mais campos, considerar agrupar os dados de desfazer (`K_PREV_*`) num único array.

## 6. Pontos sem problema
- Strings da `MainView` e do `GoalPickerView` são carregadas uma vez, no `initialize`.
- O único bitmap é o ícone (196–727 B). Não há bitmaps grandes.
- `Store.load` faz cerca de 20 leituras uma vez, ao abrir. `refreshDay` só grava na virada do dia.
- Não há conexão nem `Communications`. O app não tem nenhum timer periódico.
