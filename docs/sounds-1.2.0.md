# Sons do app (melodias) para a versão 1.2.0: parecer técnico

Parecer do especialista Connect IQ (2026-12-10). Fontes: SDK 9.3.0 instalado (`doc/Toybox/Attention.html`, `Attention/ToneProfile.html`, `WatchUi/Menu2InputDelegate.html`, `Notifications.html`, `System/DeviceSettings.html`), `Devices/<id>/compiler.json` e `<id>.api.debug.xml` dos 65 ids do manifest, e relatos no fórum de desenvolvedores da Garmin.
**[certo]** = documentação oficial ou arquivos do SDK. **[fórum]** = relato de desenvolvedores ou da equipe Garmin no fórum. **[testar]** = só o relógio real confirma.

## Resumo
- **É viável, com uma ressalva séria.** Existem dois tipos de som: os tons do sistema (`TONE_*`) e as melodias próprias (`ToneProfile`). Nenhum dos dois funciona em todos os aparelhos, e a API não diz qual funciona em cada um.
  - Relógios com **beeper** (gerador de tom) tocam as melodias próprias.
  - Relógios com **alto-falante** (fēnix 8, FR570/970, Venu 3/4…) **não tocam `ToneProfile`**. Neles, os `TONE_*` saem como áudio pré-gravado.
- **Os vívoactive 5 e 6 não têm `playTone` no SDK**, nem `ToneProfile` **[certo]**. Os outros 63 ids têm os dois símbolos **[certo]**.
- **O som do lembrete (notificação) não é controlável [certo].** `Notifications.showNotification` (API 5.1.0) aceita só as opções `:body`, `:data`, `:icon`, `:actions` e `:dismissPrevious`. Além disso, `Toybox.Attention` não lista o contexto Background entre os seus contextos de execução (Audio Content Provider, Data Field, Glance, Watch App, Widget). O lembrete segue os alertas do relógio.
- **O Menu2 não tem evento de foco [certo].** Os callbacks do `Menu2InputDelegate` no 9.3 são `onBack`, `onDone`, `onFooter`, `onNextPage`, `onPreviousPage`, `onSelect`, `onTitle` e `onWrap`. A prévia só pode tocar **ao selecionar**.
- O custo de memória é pequeno (cerca de +2 a 4 KB no app; background e glance não mudam).

## 1. Quais aparelhos tocam

**Nenhum campo dos JSON do SDK indica áudio [certo].** Em `compiler.json` e `simulator.json` não há "tone", "speaker", "audio" nem lista de capacidades. O único indício está no `<id>.api.debug.xml`: os símbolos `playTone` e `ToneProfile` existem nos 63 ids e faltam nos `vivoactive5` e `vivoactive6`. Por isso, nos vívoactive, `Attention has :playTone` é falso. A doc do módulo avisa: "the vivoactive does not have a tone generator and will trigger an error if an app attempts to play sounds".

**Beeper ou alto-falante [fórum].** Os relatos são estes:
- **Brandon.ConnectIQ (equipe Garmin), relato "fenix 8 – no sound when using toneprofile", status Acknowledged:** perfis de tom provavelmente falham em aparelhos com alto-falante, o que inclui "most of the newer products". A API não sabe distinguir os dois tipos de hardware, e há um ticket aberto sem prazo.
- **Venu 3:** `ToneProfile` não toca, `TONE_KEY` e `TONE_ERROR` ficam mudos e os demais `TONE_*` tocam. O simulador toca tudo.
- **FR165 (um único relato, de usuário e não da equipe):** o oposto. Nenhum `TONE_*` toca e o `ToneProfile` funciona. Se isso for verdade, **o `TONE_SUCCESS` atual já pode estar mudo no FR165** **[testar]**.
- **epix 2 e fēnix 5X Plus:** `ToneProfile` funciona.

| Família (ids do manifest) | Hardware provável | `TONE_*` | `ToneProfile` |
|---|---|---|---|
| Forerunner 255/255s (+Music), 265/265s, 955, 965 | beeper | sim | sim |
| Forerunner 165/165m | beeper | **talvez não** (relato) | sim |
| Forerunner 70, 170/170m | desconhecido (lançamentos recentes) | [testar] | [testar] |
| Forerunner 570 (42/47), 970 | alto-falante (confirmado nas fichas) | sim, pré-gravado | **não** |
| fēnix 7 / 7 Pro / 7S / 7X (todas) | beeper | sim | sim |
| epix 2 / Pro (42/47/51) | beeper | sim | sim (relato) |
| fēnix 8 (43/47, Pro, Solar) | alto-falante | sim, pré-gravado | **não** (relato da Garmin) |
| fēnix 9 (todas), fēnix E | provável alto-falante no 9; E [testar] | [testar] | [testar], provável não no 9 |
| MARQ 2 / 2 Aviator | beeper | sim | sim (provável) |
| MARQ 3 | [testar] | [testar] | [testar] |
| D2 Mach 1 | beeper (base epix 2 Pro) | sim | sim (provável) |
| D2 Mach 2 / 2 Pro | provável alto-falante (base fēnix 8) | sim | provável não |
| Descent Mk3 / G2 | beeper (provável) | sim | [testar] |
| Enduro 3 / 4 | beeper (provável) | sim | [testar] |
| Instinct 3 AMOLED | beeper | sim | [testar] |
| Approach S50 / S70 | [testar] | [testar] | [testar] |
| Approach S72 | alto-falante (fichas) | sim | provável não |
| Venu 3 / 3S / 4 | alto-falante | sim, exceto KEY/ERROR | **não** |
| vívoactive 5 / 6 | sem som | **não existe** | **não existe** |

**Regra de build proposta**

1. **Sons do app (`Caps.SOUNDS`).** Tecnicamente não há motivo para limitar aos Forerunner: os 63 ids têm `playTone`, e a checagem `Attention has :playTone` já protege o caso sem som.
   - Proposta: **ampliar para todos, menos os vívoactive.** O padrão seguro para aparelho novo continua "sem sons".
   - Isso altera a regra do usuário "sons só nos Forerunner", então é **decisão do comandante/usuário**.
   - Se ampliar, o teste `testCapsSounds`/`DOTS_LEFT == SOUNDS` deixa de valer e precisa ser revisto.
2. **Nova capacidade `Caps.CUSTOM_TONES`** (anotações `custom_tones` / `no_custom_tones`, padrão `false`):
   - **true** só nas famílias de beeper conhecidas: FR165/255/265/955/965, fēnix 7, epix 2, MARQ 2, D2 Mach 1. Se o relógio real confirmar, entram também Enduro, Instinct 3, Descent, FR70/170, Approach S50/S70 e fēnix E.
   - **false** nos demais. Neles a lista mostra só os tons do sistema, o que evita oferecer melodias que ficariam mudas (fēnix 8, FR570/970, Venu, D2 Mach 2, S72).
3. Se o comandante preferir não ampliar: manter os Forerunner e aplicar `CUSTOM_TONES = false` no FR570/970.

## 2. Tons do sistema e melodias próprias

**`Attention.playTone(options)` [certo].**
- API 1.0.0 com `Tone`. A forma com dicionário `{:toneProfile => Array<ToneProfile>, :repeatCount => Number}` existe desde a API 3.1.0.
- `ToneProfile(frequência Hz, duração ms)` também é da API 3.1.0. A doc não informa número máximo de notas nem faixa de frequência. Valores inválidos lançam exceção. `:repeatCount` não é necessário aqui.
- **Não há função para parar um tom.**
- O `minApiLevel` 5.1.0 cobre tudo isso.

**Constantes `TONE_*` (as 19 estão nos 63 ids):** KEY 0, START 1, STOP 2, MSG 3, ALERT_HI 4, ALERT_LO 5, LOUD_BEEP 6, INTERVAL_ALERT 7, ALARM 8, RESET 9, LAP 10, CANARY 11, TIME_ALERT 12, DISTANCE_ALERT 13, FAILURE 14, SUCCESS 15, POWER 16, LOW_BATTERY 17, ERROR 18.

Para comemoração, as boas candidatas são **SUCCESS**, **ALERT_HI** (termina em nota alta), **CANARY** (soa bem até no alto-falante do Edge 1050, segundo o fórum) e **POWER**. Evitar:
- KEY e ERROR (mudos no Venu 3);
- FAILURE, LOW_BATTERY, ALARM, STOP e RESET, que têm sentido negativo ou de alarme;
- LOUD_BEEP, que é estridente.

Se um tom é agradável ou não, só ouvindo: o simulador não reproduz o timbre do aparelho **[testar]**.

**Melodias próprias (só onde `CUSTOM_TONES`).**
- Piezo soa mais alto entre 2 e 4 kHz. Abaixo de ~1 kHz fica fraco **[fórum/testar]**.
- Sem pausas: a frequência 0 como silêncio não está documentada.
- Cada melodia dura no máximo 1,2 s, para não invadir a animação seguinte.

| Nome sugerido | Notas (Hz, ms) | Duração |
|---|---|---|
| Fanfarra (meta) | C7 2093·100, E7 2637·100, G7 3136·100, C8 4186·350 | 650 ms |
| Gota | G7 3136·70, C8 4186·70, G7 3136·70, E8 5274·200 | 410 ms |
| Vitória (recorde) | G6 1568·110, C7 2093·110, E7 2637·110, G7 3136·110, E7 2637·90, G7 3136·450 | 980 ms |
| Sino (medalha) | C8 4186·150, G7 3136·150, C8 4186·150, G8 6272·450 | 900 ms |

**Lista proposta por evento** (a mesma nos três):
- Sem som;
- Clássico (`TONE_SUCCESS`, o som atual);
- Alerta (`TONE_ALERT_HI`);
- Pássaro (`TONE_CANARY`);
- e, só onde `CUSTOM_TONES`, Fanfarra, Gota, Vitória e Sino.

São 4 itens sem melodias próprias e 8 com elas. **Padrões sugeridos:** meta = Fanfarra, recorde = Vitória, medalha = Sino onde houver `CUSTOM_TONES`; nos outros, Clássico nos três. A decisão é do comandante, porque muda o som de quem já usa (hoje é `TONE_SUCCESS`).

## 3. Prévia, tons do relógio, Não perturbe e treino

**Sem prévia ao focar [certo].** A escolha que funciona com aparência nativa usa um Menu2 por evento:
- Selecionar um item toca a prévia, grava a escolha, atualiza o sublabel do item escolhido e **não fecha o menu**.
- BACK volta. Assim o usuário experimenta vários itens em sequência.
- Não usar `CustomMenuItem.draw` para tocar no foco: `draw` é chamado várias vezes e não serve para efeitos.
- Uma tela própria com UP/DOWN tocando a cada mudança é possível, mas sai do padrão nativo, custa mais memória e conflita com segurar UP no FR, que é o MENU do sistema.

**`tonesOn` [certo: o campo existe desde a API 1.0.0]:**
- O app já se cala quando `tonesOn` é falso. Não se sabe se o próprio firmware também silencia `playTone` **[testar]**.
- Sugestão: com `tonesOn` falso, a tela Sons mostra no sublabel que os tons do relógio estão desligados, em vez de uma prévia muda sem explicação.

**Não perturbe [certo: `DeviceSettings.doNotDisturb`, API 2.1.0, com `has`].**
- Os tons dos eventos devem respeitar o DND, como os lembretes já respeitam. Hoje o `Feedback.tone` não checa: correção sugerida.
- A prévia é um pedido explícito do usuário e pode ignorar o DND. Decisão do comandante.
- Se o firmware silenciar mesmo assim, fica mudo **[testar]**.

**Treino.** O watch app em primeiro plano raramente convive com uma atividade gravando. Se o comandante quiser, pode checar `Activity.getActivityInfo().timerState`, como o background já faz. Risco baixo.

**Interromper.** Não existe API para isso. Se `playTone` for chamado com um tom já tocando, não se sabe se ele substitui o atual, entra na fila ou é ignorado **[testar]**. Mitigação: melodias com no máximo 1,2 s e uma única prévia por toque.

**Simulador.** Toca `ToneProfile` em qualquer aparelho. Não simula o alto-falante nem o FR165.

## 4. Memória e armazenamento

**Memória.**
- Limite mais baixo de watch app entre os 65 ids: **512 KB (fr255, fr255s)**; os outros têm 768 KB **[certo]**. O app ocupa 63,7 KB estáticos, então há folga grande.
- Guardar as notas como uma única constante `Array<Number>` (pares Hz/ms, cerca de 22 notas) e criar os `ToneProfile` só na hora de tocar. Custo estimado:
  - tabela: ~0,3 KB;
  - menu Sons e delegate: ~1,5 a 2 KB;
  - strings: 8 a 10 nomes por idioma, ~0,3 KB no idioma carregado.
- Total de +2 a 4 KB. Background e glance não mudam: o módulo de sons não leva `(:background)` nem `(:glance)`.

**Chaves.**
- A próxima livre é **44**: a 38 está reservada e 40 a 43 estão em uso **[certo, Store.mc/Reminder.mc]**.
- Proposta: `K_TONE_GOAL` = 44, `K_TONE_BEST` = 45, `K_TONE_MEDAL` = 46. Cada uma guarda o **id estável** da melodia: 0 = Sem som, 1 = Clássico, 2 = Alerta, 3 = Pássaro, 10 a 13 = melodias próprias. Ids nunca são renumerados.
- Chave ausente usa o padrão do build. Valor inválido, ou melodia própria num build sem `CUSTOM_TONES`, também volta ao padrão.

**K_SOUNDS (20)**, duas opções para o comandante:
- **A (recomendada):** remover o interruptor geral. "Sem som" passa a ser escolhido por evento, e o "Tons" do próprio relógio já funciona como chave geral. Migração v6→v7 idempotente: se `K_SOUNDS == false`, grava 0 nas três chaves novas; senão, deixa as três ausentes (padrão). `K_SOUNDS` só é apagada depois de migrada (regra permanente).
- **B:** manter "Sons do app" como interruptor geral no topo de Ajustes → Sons, com as três escolhas abaixo. Não precisa de migração: o esquema continua v6 e as chaves novas ficam ausentes até o primeiro uso. O preço é um item a mais e a redundância com o "Tons" do relógio.

## 5. Riscos e o que validar no relógio real
1. **Som mudo sem aviso:** `ToneProfile` em relógio com alto-falante; `TONE_*` no FR165. Validar ao menos FR255, FR265, FR165, FR570/970, fēnix 7, fēnix 8, epix 2 e Venu 3/4. Depois disso, ajustar a lista `custom_tones` do jungle.
2. Timbre e volume de cada melodia (piezo × alto-falante) e se as frequências acima de 5 kHz soam bem (Gota, Sino).
3. Se o firmware silencia `playTone` com Tons desligados ou com DND.
4. Chamada de `playTone` durante outro tom: substitui, enfileira ou ignora.
5. Sincronia com a animação: meta, recorde e medalha em sequência não podem sobrepor os sons.
6. A FAQ da loja deve dizer que o lembrete segue os alertas do relógio e que os vívoactive não têm som.
