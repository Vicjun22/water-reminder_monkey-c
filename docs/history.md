# WaterReminder — histórico completo de decisões (até a 1.2.0)

Conteúdo integral do CLAUDE.md até 2026-12-13. Consultar só quando precisar do motivo de uma decisão antiga; as regras vigentes estão no CLAUDE.md.


App Connect IQ (Monkey C) para relógios Garmin que lembra o usuário de beber água e registra o consumo diário.
Este arquivo é a fonte da verdade para a sessão principal e para todos os agentes em `.claude/agents/`.
Qualquer decisão nova de produto ou técnica deve ser registrada aqui.

## Princípios
- 100% offline. Sem conexão com celular ou internet, sem coleta de dados.
- Aparência e comportamento de app nativo Garmin.
- Bateria e memória são prioridade: só redesenhar a tela quando algo muda; sem timers desnecessários.
- Toque e botões em todos os aparelhos: toda tela e toda ação têm os dois caminhos completos, nenhum é secundário. Onde o aparelho não tem tela de toque (FR255 / FR255 Music), o app funciona inteiro só pelos botões.

## Dispositivos-alvo

| Produto | ID | Tela | Tipo | Touch | Teclas (SDK) | API | Memória app / bg / glance | Ícone |
|---|---|---|---|---|---|---|---|---|
| Forerunner 255 | `fr255` | 260×260 | MIP 64 cores, sem alpha | não | enter, up, down, esc, menu (=segurar UP) | 5.2.0 | **512 KB** / 64 / 64 | 40² |
| Forerunner 255 Music | `fr255m` | 260×260 | MIP 64 cores, sem alpha | não | igual fr255 | 5.2.0 | 768 KB / 64 / 64 | 40² |
| Forerunner 265 | `fr265` | 416×416 | AMOLED | sim | igual fr255 | 5.2.0 | 768 KB / 64 / 64 | 60² |
| vívoactive 5 | `vivoactive5` | 390×390 | AMOLED | sim | enter (cima), esc (baixo), menu (=segurar baixo) | 5.2.0 | 768 KB / 64 / 64 | 56² |
| vívoactive 6 | `vivoactive6` | 390×390 | AMOLED | sim | enter (cima), esc (baixo), **sem menu** | 6.0.3 | 768 KB / 64 / 64 | 54² |

`minApiLevel` = 5.2.0. Fonte: `compiler.json`/`simulator.json` do SDK 9.3.0.

Observações:
- Não existe "265 Music" no SDK (confirmado): o FR265 já tem música. São 5 aparelhos.
- vívoactive não tem UP/DOWN: navegação por swipe/toque. vívoactive 6 não tem tecla MENU: nunca depender só de `onMenu`.
- O FR255 e o FR255 Music não têm tela de toque (limitação do hardware). Nesses dois, tudo pelos botões; nos demais, toque e botões completos.

## Idiomas
- Inglês (`eng`, padrão), Português (`por`), Espanhol (`spa`).
- Strings em `resources/strings/strings.xml` (inglês) e `resources-por/`, `resources-spa/`.
- O app segue o idioma do relógio. Troca de idioma dentro do app está **fora do escopo** por enquanto (custo de memória).
- Nenhum texto fixo no código. Toda string vem dos resources.

## Regras de layout (tela redonda)
- Posições e tamanhos sempre relativos à tela (`dc.getWidth()`/`getHeight()`), nunca em pixels fixos de um único aparelho.
- Zona segura: texto longo só na faixa central. No topo e na base cabem poucas palavras; cada linha deve caber na corda do círculo naquela altura.
- Cada texto é validado no idioma mais longo (normalmente português ou espanhol) em 260×260, o pior caso.
- Fundo preto. No AMOLED economiza bateria e evita marca na tela; no MIP garante contraste.
- Paleta limitada que funcione nas 64 cores do MIP.

## Restrições da plataforma
- Watch app não roda em segundo plano. Lembretes usam **background service** com eventos temporais (intervalo mínimo de 5 minutos).
- O background pode pedir para abrir o app (`Background.requestApplicationWake`), o que mostra um pop-up de confirmação. Vibração e som seguem as configurações do relógio. O comportamento varia por modelo: validar no simulador e no aparelho real.
- O background tem memória bem menor que o app. Código do background fica em módulos anotados com `(:background)` e deve ser mínimo.
- A sequência de dias (streak) é calculada ao abrir o app ou no background, comparando datas salvas. Nunca depender de o app estar aberto à meia-noite.
- Glance: os cinco modelos suportam. Resumo no formato "1,2 L / 2,5 L".

## Funcionalidades

### Etapa 1 — Estrutura inicial (concluída, aprovada pelo usuário em 2026-12-09)
Status 2026-12-09: compila nos 5 aparelhos com `-l 3 -w` sem avisos; 6 testes de lógica passam (fr255). Navegação, toque e segurar START ainda não exercitados no simulador.
Decisões do programador: toque e START separados (toque vai para onTap por posição); fuso para trás não zera o dia; baixar a meta abaixo do total conta a sequência, subir depois não desconta; versão do app em `VERSION` em `SettingsMenu.mc` (0.1.0).
Pendências conhecidas: com o app aberto na virada da meia-noite, o dia só vira na próxima interação; conferir se "2500 ml" cabe em NUMBER_HOT no 260 px.
Objetivo: projeto Monkey C compilando para os 5 aparelhos, com as 4 telas abaixo navegáveis. O fluxo será refinado nas próximas etapas.

Idioma: se o relógio estiver em um idioma fora de EN/PT/ES, o app aparece em inglês (padrão em `resources/`).

**Navegação (decidida)**
- Principal → START/ENTER ou toque no centro → **Adicionar água** (Menu2 com 100, 150, 200, 250, 300, 500, 750 ml).
- Principal → segurar START 3 s (timer em onKeyPressed/onKeyReleased) **ou** toque longo (`onHold`) → +500 ml direto, com vibração e aviso na tela. Ignorar o onSelect que chega ao soltar.
- Principal → DOWN / swipe para cima (`onNextPage`) **ou** MENU (`onMenu`, onde existir) → menu **Opções** (Menu2): Meta por peso, Meta manual, Configurações. Dica visual discreta na base ("Mais"); tocar nela também abre Opções (único caminho visível no vívoactive 6).
- BACK na principal sai do app.

1. **Tela principal**: água bebida hoje / meta do dia (ex.: "1250 / 2500 ml") com anel de progresso na borda, e a sequência de dias atual (nome definido pela Localização).
2. **Meta por peso**: tela própria, número grande no centro. UP/DOWN ou swipe ajustam 1 kg (30–200 kg, padrão 70); toque na metade de cima/baixo também ajusta. Mostra embaixo a meta resultante (35 ml/kg, arredondada para 50 ml, limitada a 6.000 ml). START/toque no número confirma e salva peso e meta; BACK cancela.
3. **Meta manual**: mesma tela, ajustando a meta em passos de 100 ml (1.000–6.000 ml, padrão 2.500). Confirma/cancela igual.
4. **Configurações** (Menu2, só no relógio, sem settings pelo celular por enquanto): Vibração (liga/desliga), Zerar hoje (com confirmação), Sobre (versão).

Unidades fixas nesta etapa: ml e kg.

Dados salvos (Application.Storage): total do dia, data do dia, meta, peso, sequência atual, melhor sequência, data do último dia com meta atingida. O dia "vira" comparando datas ao abrir o app.

### Etapa 2 — Adicionar água, animações, conquistas e opções (implementada e auditada; falta teste manual)
Status 2026-12-09: v0.2.0, Store esquema v2 com migração da v1. Compila nos 5 aparelhos com `-l 3 -w` sem avisos; 15 testes passam (fr255, vivoactive6). Background ≈ 2,3 KB estático. `ReminderService` encerra com `Background.exit(null)` (correção do comandante).
Decisões do programador: sons por build (`monkey.jungle`: base exclui `sounds`, Forerunner excluem `no_sounds`; módulo `Caps`); animações e tom só na primeira vez que a meta é batida no dia; treino = timer ligado ou pausado; 22:00 ainda lembra; tolerância de 120 s para evento adiantado; no teto, segurar START mostra "Meta atingida!" aos 3 s.
Auditorias (docs/audits/*-etapa2.md) corrigidas: datas no futuro tratadas como dia novo; ordem de gravação TOTAL→DAY; migrate() protegido; background retorna cedo; trilho do anel mais escuro em AMOLED (por `requiresBurnInProtection`); cache de textos. Não feito por decisão: agendar com `Moment` no início da janela (mantido `Duration` pela robustez). K_DAY inválido zera o total (não se sabe de que dia é). 16 testes passam (fr255).
Pendências: "Symbol Not Found Error" visto uma vez no simulador após reiniciá-lo, não reproduzido; glance não feito; virada da meia-noite com app aberto.

**Adicionar água**
- START/OK na principal abre a tela de adição: opções rápidas (as da Etapa 1) + **Personalizado** (picker de quantidade, reaproveitando a tela de meta).
- ~~Teto: o total do dia não passa de **100% da meta** (decisão do usuário, sem margem extra). Uma adição que passaria da meta é cortada na meta; se a meta já foi atingida, nada é somado e aparece "Meta atingida!".~~ **Substituído** (sem teto): ver "Decisões do usuário após a revisão do beta crítico".
- ~~O percentual exibido nunca passa de 100%.~~ **Substituído** (sem teto): mostra o percentual real.

**Animações** (curtas, ≤ ~3 s, sem timer ativo depois que terminam; toque/botão pula)
- Meta do dia atingida: dispara uma vez por dia, quando o total cruza a meta.
- Nova melhor sequência: dispara quando a sequência atual passa a melhor. Se as duas acontecem juntas, mostrar em sequência (meta primeiro), sem sobrepor.

**Conquistas** (item no menu Opções, logo acima de Ajustes): mostra sequência atual e melhor sequência.

**Ajustes**
- **Notificações** (lembretes de beber água):
  - Ligadas/desligadas. Vibração e som do lembrete seguem a configuração de alertas do próprio relógio: o app **não consegue** controlá-los (Attention é proibido no background). Por isso **não há item "Som"** nas notificações (decisão do comandante, informada ao usuário).
  - Modo padrão: das 8h às 22h, a cada 1 h. Modo personalizado: início, fim e intervalo escolhidos pelo usuário.
  - Não lembrar se há um treino/atividade em andamento no relógio.
  - Não lembrar se a meta do dia já foi atingida (aprovado pelo usuário).
  - Não lembrar se o usuário registrou água há menos de um intervalo (aprovado pelo usuário).
  - O usuário reforçou: nada de lembrete durante treino.
- **Zerar hoje**: volta o total bebido do dia para 0; a meta configurada não muda (confirmado pelo usuário).
- **Zerar sequência**: volta a sequência atual para 0 e mantém a melhor.
- **Versão**: mostra a versão do app (o "Sobre" atual).

**Decisões de design (Etapa 2)**: specs em `docs/screens/02, 03, 06–09`.
- ~~Teto = meta; cada adição soma min(N, meta − total). No teto, START/toque/atalho não abrem o menu: mostram "Meta atingida!" por 2 s com 1 vibração.~~ **Substituído** (sem teto): ver "Decisões do usuário após a revisão do beta crítico".
- Personalizado: 50–1000 ml, passo 50, começa em 250.
- Animações desenhadas pela própria MainView com o timer existente (5 quadros de 200 ms + pausa sem redesenho). Recorde só anima a partir de 2 dias.
- Vibração (feedback dentro do app) continua como ajuste separado dos lembretes.
- Conquistas (meta batida, novo recorde) sempre vibram junto com a animação (pedido do usuário), respeitando o ajuste Vibração.
- **Sons do app** (ajuste em Ajustes, ligado por padrão): tom ao bater a meta e no novo recorde, ~~só nos Forerunner~~ (substituído: ver "Decisões 1.2.0"). Habilitado por configuração de build por aparelho, não por ID no código; aparelho novo começa sem sons.
- Lembretes **ligados por padrão** no modo padrão. Horários em passos de 30 min; intervalos 30/45/60/90/120/180 min.

**Implementação dos lembretes (parecer do especialista, SDK 9.3)**
- `Notifications.showNotification` chamado no background (`onTemporalEvent`), API 5.1.0, nos 5 aparelhos. Permissões: `Background` e `Notifications`, nada mais.
- Um evento temporal recorrente (`Duration` = intervalo escolhido). Cada disparo, o background decide: dentro da janela de horário, meta não atingida, último registro há mais de um intervalo, sem treino em andamento (`Activity.getActivityInfo().timerState`, a validar no aparelho real).
- Background mínimo: lê só as chaves de que precisa e grava só a chave própria (hora do último lembrete); nunca o total do dia. Strings usadas no background com `scope="background"` nos 3 idiomas.
- `subTitle` não aparece nesses aparelhos: texto vai em título + `:body`.
- A validar no relógio real: vibração/"Não perturbe", filtro de treino, evento com o app aberto.

### Etapa 3 — Nível PRO: experiência nativa (implementada; falta teste manual e auditoria)
Status 2026-12-09: v0.3.0, Store esquema v3 (chaves 21–24; peso em décimos de kg; migração v1/v2→v3 idempotente). Compila nos 5 aparelhos com `-l 3 -w` sem avisos; 20 testes passam (fr255, vivoactive6). Memória estática: app 32,4 KB, background 3,4 KB, glance 4,5 KB. `Reminder` é `(:background :glance)`. Novos: `Units.mc`, `WaterGlance.mc`, `GoalMenu`.
Decisões do programador: aberto por ação de notificação, o aviso não mostra "BACK desfaz" (só toque ou menu desfazem); glance usa fontes MEDIUM→SMALL→TINY; meta manual fora da grade de 100 é mantida como está. `AchCurrent`/`AchBest` saem na Etapa 4.
**Bug relatado pelo usuário (2026-12-09): navegação com problema no FR255** (detalhes não informados; usuário pediu para terminar a Etapa 4 e então testar, simular e corrigir toda a navegação; o tester e o beta-user devem navegar). Só no relógio real: botão da notificação e `launchedFromNotification`, timer longo até a meia-noite, rodapé do Menu2, glance.
- **Glance**: resumo no carrossel de widgets (total / meta + anel), nos 5 aparelhos.
- **Desfazer o último registro** de hoje (não só "Zerar hoje").
- **Virada da meia-noite com o app aberto**: a tela vira o dia sozinha, sem interação.
- **Botões na notificação** (ex.: "+ garrafa" e "Mais tarde"); se possível, registrar sem abrir o app.
- **Unidades oz/lb** seguindo a configuração do relógio; internamente sempre ml/kg.
- **Garrafa favorita**: o usuário define o tamanho; vira a 1ª opção rápida e o valor do atalho de segurar START (padrão 500 ml, mantendo o comportamento atual).

- **Da revisão do beta crítico (adotado pelo comandante):**
  - Desfazer imediato: após cada adição, aviso de 2 s "+N ml · BACK desfaz" (toque no aviso também desfaz), além do item Desfazer.
  - Menu Adicionar abre com foco na garrafa favorita.
  - Dica do atalho de segurar START: mostrada uma vez na primeira abertura e no rodapé do menu Adicionar.
  - Uma única frase por idioma para "meta atingida" (hoje PT e ES usam duas) e texto claro para "Zerar sequência" (substituir "Zerar dias").
  - Glance tem prioridade sobre oz/lb na ordem de implementação.
  - Spec 01-main.md deve listar o toque em "Mais" (já implementado em MainDelegate.onTap).

- **Decisões de design (specs 01–03, 06–11)**: desfazer até 5 registros de hoje (pilha `K_UNDO`; item Desfazer por último no menu Adicionar); prévia do atalho em 0,5 s, adição em 1,5 s; acima de 100% a linha mostra "140% da meta" em verde; Conquistas em uma tela com gráfico de 7 dias (`WeekdayLetters`); glance com barra horizontal e litros ("1,2 / 2,5 L"); botão da notificação mostra o valor da garrafa ("+500 ml"); meta inteligente desligada por padrão.
- **Respostas do comandante às dúvidas do designer**: (1) rodapé do Menu2 e glifos de `FONT_GLANCE_NUMBER` o programador confere no simulador; usar o fallback da spec se faltar. (2) Pergunta pós-treino ignora janela de horário e meta; só para treinos ≥ 10 min. (3) Ao abrir o app por um botão da notificação, BACK sai normalmente (não desfaz); desfazer só pelo toque no aviso ou pelo menu. (4) Conquistas sem o rótulo "Sequência atual" está ok.

### Revisão de navegação v0.4.1 (concluída 2026-12-09)
Tester (docs/tests/navegacao-0.4.0.md) e beta-user navegaram. Corrigido: START curto independe da ordem onSelect/onKeyReleased (`WaterLogic.pressStep`; abre 0,3 s após soltar se o onSelect não vier; sempre uma vez) — provável causa do bug relatado no FR255; janela do desfazer conta do soltar e dura 4 s; tecla/toque presos expiram em 3 s; bloqueio de 1 s só para BACK; picker só confirma com START apertado dentro dele ou no ✓ (tocar no número não confirma) e repete ao segurar (timer só enquanto segura); glance encurta o título se não couber. Do beta-user: `UndoHintTouch` em aparelhos com toque, `UndoHintMenu` após ação de notificação; 250 ml (ou 8 oz) em 2º no menu; Meta inteligente no submenu Meta; Início/Fim/Intervalo sempre visíveis e editar muda para Personalizado. Regras detalhadas na spec 01 ("Revisão de navegação v0.4.1"). Compila nos 5, 28 testes passam; app 37,4 KB.
Só no relógio real: ordem real dos eventos do START; segurar UP no FR (também é MENU do sistema) no picker; segurar o botão de cima nos vívoactive; `onRelease` após toque longo.

### Correções das auditorias da Etapa 4 — v0.4.2 (concluída 2026-12-09)
Auditorias: docs/audits/security-etapa4.md (pronto para a loja quanto a segurança/privacidade) e performance-etapa4.md. Aplicado: duração de treino limitada a 24 h; `K_SMART_LAST` no futuro recalcula o dia; ordem de gravação da meta inteligente; histórico de atividades nunca guardado inteiro (background só a mais recente; meta inteligente filtra por início de hoje; laços param em 30 itens; sem `Gregorian` por item); época do `startTime` = o candidato (bruto ou deslocado pela época Garmin) mais próximo de agora que não esteja no futuro; chave 29 `K_HIST_DAY` (virada idempotente do histórico; esquema continua v4, ausente = -1); glance com cache; anel cheio `0x00AA55` em AMOLED. **`UserProfile.getProfile()` só para `sleepTime`/`wakeTime` (v0.6.0).** Compila nos 5; 30 testes passam (fr255, vivoactive6). Memória estática: app 38,5 KB, background 4,8 KB, glance 6,3 KB.
Só no relógio real: ordem do iterador do histórico de atividades (se for da mais antiga para a mais nova, o limite de 30 pode perder o treino recente); pico de memória com histórico cheio.

### Etapa 4 — Nível PRO: diferenciais (implementada e revisada)
Status 2026-12-09: v0.4.0, Store esquema v4 (chaves 25–28: `K_HISTORY` com % da meta por dia, -1 = sem dado; `K_SMART_LAST`…). Permissão nova `UserProfile`. Compila nos 5 aparelhos com `-l 3 -w`; 26 testes passam. Memória estática: app 35,7 KB, background 4,4 KB, glance 5,5 KB. Correções da auditoria de segurança da Etapa 3 (B1–B4, `:dismissPrevious`) aplicadas.
Decisões do programador: ao ligar a meta inteligente, treinos de hoje já feitos contam; Opções mostra a meta base e a principal mostra base + extra; extra que sobe a meta não tira a sequência já contada; pós-treino só com lembretes ligados, lê o treino mais recente do histórico (terminado há < 2 h); < 10 min não pergunta; duração desconhecida pergunta; módulo `Workouts` no background.
Só no relógio real: se o histórico já tem o treino quando `onActivityCompleted` dispara; época de `startTime`.
- **Meta inteligente**: após um treino, somar água à meta do dia proporcional à duração (proposta: +500 ml por hora, arredondado a 50 ml, teto diário de +1.500 ml), com ajuste liga/desliga.
- **Histórico de 7 dias**: gráfico de barras simples (dias com meta batida ou não).

### Decisões do usuário após a revisão do beta crítico (2026-12-09) — valem sobre as etapas anteriores
- **Sem teto na meta**: registrar tudo o que foi bebido; o anel fica cheio e o texto mostra o valor real (ex.: "3500 / 2500 ml", "140%"). Substitui o teto de 100% da Etapa 2. Manter só um limite técnico de sanidade (`TOTAL_MAX`). "Meta atingida" continua como comemoração (uma vez por dia), não como bloqueio.
- **Atalho de segurar START: 1,5 s** (era 3 s); toque longo continua como alternativa.
- **Pergunta pós-treino** entra na Etapa 4: ao terminar um treino, notificação "Bebeu durante o treino?" com botão "+ garrafa".
- **Menus**: um item **Meta** (abre a escolha entre "Por peso" e "Manual"); **Conquistas** ganha o histórico de 7 dias; **"Zerar sequência" sai** dos Ajustes (a migração não perde a sequência).

### Parecer técnico das Etapas 3 e 4 (especialista, SDK 9.3)
- **Glance**: `getGlanceView()` + classe `(:glance)`, 64 KB, `liveUpdates` nos 5. Lê o Storage pelas funções de `Reminder` (nunca `Store`/`MainView`). Não pintar fundo (AMOLED tem tema). Área útil por aparelho: fr255 176×93, fr265 275×120, va5 260×141, va6 274×146.
- **Notificação**: botão não registra sem abrir o app. Um botão "+ garrafa": abre o app (`onStart` com `:launchedFromNotification`), registra e mostra o aviso. "Mais tarde" = fechar a notificação (o próximo lembrete vem no intervalo). Ação idempotente: dia + hora do lembrete em `:data`.
- **Meia-noite**: Timer único em one-shot até a próxima meia-noite + 2 s; rearmar depois de animações/avisos; checar o dia em `onShow`; parar em `onHide`.
- **Unidades**: `weightUnits == UNIT_STATUTE` → oz e lb. Guardar sempre ml; peso passa a ser guardado em décimos de kg (migração). Opções em oz redondos (8/12/16/20/24), meta manual em passos de 4 oz, peso em passos de 1 lb.
- **Meta inteligente**: duração via `UserProfile.getUserActivityHistory()` (nova permissão `UserProfile`, revisar com JARVIS), calculada ao abrir o app; chave própria com a última atividade contada. Pergunta pós-treino via `registerForActivityCompletedEvent` no background → `showNotification`.
- **Histórico**: array de 7 dias numa chave, gravado só pelo foreground na virada do dia.
- **Ordem**: meia-noite + desfazer → garrafa → glance → unidades → notificação → histórico → meta inteligente/pós-treino.

### Ajustes pré-Etapa 5 — v0.5.0 (implementada 2026-12-09; falta teste do usuário no simulador)
Status: compila nos 5 com `-l 3 -w`; 32 testes passam (fr255, vivoactive6); app 40,3 KB, background 4,9 KB, glance 6,5 KB. `K_UNITS` = 30 (ausente = Automático); `Reminder.imperial()` é o único ponto de decisão da unidade (app, glance com unidade no cache, lembrete). Conquistas: View única com `_page`, sem timer; `Caps.DOTS_LEFT` via `monkey.jungle` (esquerda nos Forerunner, direita por padrão). PR #1 mergeado pelo usuário (squash `c5b60ab`, scroll infinito incluído); tag e Release `0.5.0` (pré-lançamento) publicadas.
- **Unidades no app**: o usuário não achou como trocar oz → ml (hoje só segue `weightUnits` do relógio). Novo item em Ajustes **Unidades**: Automático (segue o relógio, padrão — mantém o comportamento atual), Métrico (ml/kg), Imperial (oz/lb). Internamente continua tudo em ml e décimos de kg; trocar a unidade nunca altera valores salvos. O glance e o lembrete (background) respeitam a escolha.
- **Conquistas em duas telas**: página 1 = sequência atual e melhor sequência; DOWN / swipe para cima → página 2 = gráfico da semana; UP / swipe para baixo volta à página 1; BACK sai das Conquistas a partir de qualquer página. Indicador de página no estilo Garmin. FR255 só botões; vívoactive por swipe (sem UP/DOWN).

### Conquistas PRO e resumo noturno — v0.6.0 (aprovado pelo usuário, 2026-12-09: "implemente tudo, quero que fique PRO")
Status 2026-12-09: implementada (itens 1–11 + complicação). Store esquema v5 (chaves 31–39: K_NIGHT_DAY, K_REG_AT, K_PACE, K_HIST_ML, K_LIFETIME, melhor dia ml/dia, K_GOAL_DAYS, K_MEDALS); migração v4→v5 idempotente (7 dias antigos viram os mais recentes, ml desconhecido = -1). Compila nos 5 com `-l 3 -w`; 36 testes passam; 96 strings. Memória estática: app 52,2 KB, background 6,8 KB, glance 9,4 KB. Módulo `Publish` (background) publica o % do dia na complicação. Verificações (segurança, performance, tester, beta) em andamento.
Decisões do programador: `shouldRemind` devolve NADA/LEMBRETE/NOTURNA; botão da noturna = `ACTION_NIGHT` 3; pós-treino também respeita DND/sono; recorde noturno só a partir de 2 dias; complicação = % (Number, unidade "%", faixas 0/50/100, rótulo AppName); evento registrado antes da v0.6.0 é registrado de novo uma vez para gravar `K_REG_AT`; `K_GOAL_DAYS` guardada sem exibir (inicia pelos 7 dias); K_DAY > 1 dia no futuro limpa históricos e não soma ao acumulado; marco completado sem adicionar água (baixar meta, meta inteligente) acende sem animação; gota da medalha com 0,9R de altura; ≥ 100 L mostra litros inteiros.
Correções pós-verificação (2026-12-09; relatórios docs/audits/*-v0.6.0.md, docs/reviews/0.6.0.md, docs/tests/v0.6.0.md e avaliação do beta): depois da noturna, **nenhum outro lembrete no dia**; `nextRemind` pula o início com ritmo ligado; glance com linha de estado sempre que a meta está aberta e os lembretes ligados ("No ritmo" / "Próximo: HH:MM"); com lembretes desligados a complicação só atualiza ao abrir o app (sem evento extra, por bateria); background publica a complicação só na virada do dia; `quiet()`/`inActivity()` só se for lembrar; glance com instantâneo por minuto; `K_GOAL_DAYS` removida (chave 38 reservada; próxima livre 40); "Marcos" → "Medalhas"/"Medallas"; noturna de recorde "750 ml p/ recorde: 8 dias"; página 2 sem seleção mostra hoje; dia 0% em contorno; "Sem dados" nas estatísticas vazias; medalha acesa em anel no AMOLED; raios das animações longe do texto; marcador de ritmo escondido nos 3% iniciais/finais, pen 3 px no MIP. Compila nos 5; 38 testes; 97 strings; app 53,5 KB, background 7,0 KB, glance 10,0 KB. Capturas de teste (`docs/tests/*-shots/`) ficam fora do git.
1. **Marcos (medalhas)**: 7, 30, 100 e 365 dias de sequência; 100 L bebidos no total. Medalhas acesas/apagadas desenhadas com primitivas (sem bitmaps). Desbloqueio usa a animação + vibração (+ som nos Forerunner) existentes.
2. **Estatísticas**: média diária dos últimos 7 dias, total bebido desde a instalação, dias com meta batida (ex.: "23 de 30"), melhor dia (ex.: "3,4 L em 12/12").
3. **Gráfico**: linha tracejada da meta e valor do dia ao selecionar uma barra.
4. **Falta pouco para o recorde**: texto na página de sequências quando o recorde está perto.
5. **Histórico de 30 dias** (em vez de 7), como calendário de pontos; migração do histórico de 7 dias sem perda.
6. **Notificação noturna** (regra do usuário): **só com as notificações ligadas** e **1 hora antes do horário de fim dos lembretes** (padrão 21h para fim às 22h); no máximo uma por dia; só se a meta do dia ainda não foi batida. Texto: se bater a meta hoje faz um **novo recorde** de sequência → mensagem de recorde ("falta pouco para o recorde"); senão → "Faltam X ml para a meta".
7. **Glance mais vivo**: sem água registrada, traço azul mínimo e horário do próximo lembrete em vez da barra cinza vazia.
- **Parecer técnico v0.6.0 (especialista)**:
  - Noturna: janela [F − max(60, I), F] (F = fim dos lembretes, I = intervalo; limitada pelo início), para que intervalos de 90/120/180 min também caiam nela. Ordem no disparo: lembretes desligados → nada; fora da janela comum ou meta batida → nada; em treino → nada e **não** marca (tenta no próximo disparo); se `K_NIGHT_DAY` ≠ hoje e dentro da janela noturna → grava `K_NIGHT_DAY` e `K_LAST_REMIND`, mostra a noturna e retorna (nunca duas no mesmo disparo); senão, lembrete comum. **A noturna ignora a regra "registrou há menos de um intervalo"** (decisão do comandante: é um resumo do dia). Recorde = ((último dia com meta = ontem) ? sequência : 0) + 1 > melhor.
  - Histórico: `K_HISTORY` passa a 30 dias de % (completa com -1) + array paralelo de 30 dias em ml (dias migrados com ml desconhecido). Chaves novas: total acumulado, melhor dia (ml + dia), dias com meta, marcos (bitmask), `K_NIGHT_DAY` (só o background grava), `K_REG_AT` (hora em que o evento temporal foi registrado). Tudo atualizado na virada do dia protegida por `K_HIST_DAY`. Migração: marcos de sequência acendem pelo `K_BEST` sem animação; o total de 100 L conta a partir da v0.6.0. Custo estimado: < 1 KB no Storage, +6–10 KB no app.
  - Glance: próximo lembrete = 1º reg + k·I ≥ max(agora, último lembrete + I, último registro + I, início), via `Reminder` em `(:glance)`; sem horário se lembretes desligados ou meta batida; depois do fim mostra o início de amanhã. Não usar `Background.getLastTemporalEventTime`.
  - Desenho: medalhas e calendário com primitivas; cache ao abrir; redesenhar só ao trocar de página/seleção; MIP sem alpha (apagada = contorno cinza); AMOLED com pouca área acesa.
  - Seleção de barra no gráfico no FR255: modo próprio (START entra, UP/DOWN movem, BACK sai), porque UP/DOWN já trocam de página.
- **Acrescentado pelo usuário após a análise de mercado (2026-12-09), mantendo todo o pacote (inclusive 30 dias e seleção de barra):**
  8. **Lembrete por ritmo**: o lembrete comum só dispara se o usuário estiver atrasado em relação ao ritmo esperado do dia (meta distribuída na janela de lembretes). Ajuste em Notificações, **ligado por padrão**.
  9. **Respeitar "Não perturbe" e horário de sono** do relógio: nenhum lembrete nem noturna nesses momentos (automático, sem ajuste), se a API existir nos 5 aparelhos.
  10. **Marcador de ritmo** no anel da tela principal e no glance: onde o usuário deveria estar agora.
  11. **Complicação de mostrador** com o progresso de água, se a API e a memória permitirem nos 5 aparelhos.
- **Parecer técnico dos itens 8–11 (especialista) e decisões do comandante:**
  - DND: `System.getDeviceSettings().doNotDisturb` (API 2.1.0, sem permissão, checar com `has`). Sono: `UserProfile.getProfile().sleepTime`/`wakeTime`. **Decisão do comandante:** a regra "nunca chamar `getProfile()`" passa a ser "**`getProfile()` só para ler `sleepTime` e `wakeTime`**, nunca outro campo, nunca gravado nem exibido" (revisar com JARVIS). DND/sono → nada e sem gravar.
  - Ordem de decisão no disparo do background (substitui as anteriores): 1) lembretes desligados → nada; 2) fora da janela ou meta batida → nada; 3) DND/sono → nada, sem gravar; 4) em treino → nada, sem gravar; 5) noturna (regra própria, ignora ritmo e "registrou há pouco"); 6) ritmo ligado e não atrasado → nada; 7) registrou há pouco → nada; 8) lembrou há pouco → nada; 9) lembrete comum. Passos 3, 4 e 6 são parâmetros de `shouldRemind`, com testes.
  - Ritmo: `paceTarget = goalToday × clamp(agora − início, 0, W) / W` (W = fim − início, inteiros); atrasado se `total < paceTarget − tol`, `tol = goal × I / (2W)` (meio intervalo de folga). Funções puras em `Reminder` (`:background :glance`).
  - Marcador: um traço radial curto no ângulo de `paceTarget`, sem timer; MIP 2–3 px cor sólida; AMOLED traço fino.
  - Complicação: `Toybox.Complications` (API 4.2.0, nos 5 aparelhos), permissão nova `ComplicationPublisher`, bloco `<complications>` nos resources com ícone **SVG** (illustrator). Publicar pelo app (adicionar, desfazer, virar o dia) e tentar no background (testar). Exibida por mostradores Connect IQ com `ComplicationSubscriber` e pelo Face It; mostradores nativos provavelmente não. Implementar por último.
- Conquistas passam a ter 5 páginas no scroll infinito: Sequências, 7 dias, 30 dias, Marcos, Estatísticas (spec 08).
- **Análise de mercado**: novo agente `market-analyst` (`.claude/agents/market-analyst.md`); relatórios em `docs/market/`. Primeiro relatório: `docs/market/2026-12-09-hidratacao.md` — concorrentes nos 5 aparelhos: Hydration Tracking (Garmin, nota 2,7), DrinkUp (5,0 em 7 avaliações, o mais parecido), Water Tracker PRO (pago). Diferenciais nossos: sem permissão de comunicação (o relatório v2 mostra que DrinkUp, HYDRATE+ e Easy Drink Water também não a pedem; não dizer "único"), silêncio no treino/meta/logo após beber, pós-treino, botões + toque, PT/ES. Recomendações: lembrete por ritmo (só quando atrasado), respeitar "Não perturbe"/sono, loja focada em privacidade, marcador de ritmo no anel/glance, complicação; manter grátis na 1.0.0.

### Etapa 5 — Publicação (aprovada)
- **Página na loja:** https://apps.garmin.com/apps/13c511b6-91db-4944-96fe-d0f0e259b564 (aguardando aprovação da Garmin).
- **2026-12-09**: v1.0.0 (mesmo código da 0.6.0, `VERSION` 1.0.0) enviada pelo usuário à Connect IQ Store como **app público** (decisão do usuário: o beta da Garmin exige outro app ID para virar público). Pacote `dist/WaterReminder-1.0.0.iq` (fora do git). Textos em `docs/store/listing.md`, guia em `docs/store/README.md`, `PRIVACY.md`. Teste no relógio real passa a ser feito após a publicação; correções viram 1.0.x.
- Revisão do `beta-user` de todas as telas e fluxos.
- Página da loja nos 3 idiomas (descrição, novidades, aviso de privacidade: nenhum dado sai do relógio) e roteiro de capturas de tela por aparelho.
- Teste em relógio real e beta fechado na loja Connect IQ (feito pelo usuário; a equipe prepara o roteiro).

### Versão 2 — ser o principal app de água da Connect IQ (pedido do usuário, 2026-12-09)
Pedido: melhorias para uma segunda versão; avaliar concorrentes e o que deixa o app "encantador para download"; implementar os pontos fortes dos concorrentes; avaliar mais aparelhos Garmin e mais idiomas. Em andamento: análise de mercado (`docs/market/2026-12-09-v2.md`) e parecer do especialista sobre aparelhos e idiomas (`docs/devices-expansion.md`). Depois: o comandante monta o pacote, apresenta ao usuário as escolhas de alcance (quais aparelhos e idiomas) e segue o fluxo normal (design → textos → programador → verificações).
Candidatos já conhecidos: segundo botão na notificação (copo pequeno), título do glance cortado (vívoactive 6 e FR255), meta por peso com ajuste para IMC alto.
**Delegação (2026-12-09):** o usuário ficará offline e delegou ao comandante as decisões da versão 2, inclusive aparelhos e idiomas ("eu confio em você"). Não usar ChatGPT/serviços externos para revisão (decisão do usuário). Decisão de alcance do comandante, pelo parecer `docs/devices-expansion.md`: aparelhos dos lotes 1–3 (id + ícone por tamanho; `minApiLevel` 5.1.0); Venu X1 e Instinct mono ficam para depois; idiomas alemão, francês e italiano (sem plurais eslavos nesta versão). Envio à loja continua sendo feito pelo usuário.
**Pacote v1.1.0 decidido pelo comandante** (relatórios `docs/market/2026-12-09-v2.md` e `docs/devices-expansion.md`):
1. Aparelhos lotes 1–3 (≈ 60 ids; ícones em pastas por tamanho; `minApiLevel` 5.1.0); validação por ~15 representantes.
2. Idiomas alemão (`deu`), francês (`fre`), italiano (`ita`) no app e na página da loja.
3. Quantidades rápidas editáveis no relógio.
4. Lista "Hoje" com a hora de cada registro e apagar qualquer um.
5. Dias ativos dos lembretes e "Pausar lembretes hoje".
6. "Adiar" na notificação, só se viável sem permissão nova (parecer do especialista).
7. Título do glance que nunca corta (FR255 e vívoactive 6).
8. Página da loja 2.0 (FAQ curta, descritor no título da loja, novos idiomas).
**Parecer técnico v1.1.0 (especialista) e decisões do comandante:**
- `minApiLevel` 5.1.0 com 66 ids compila sem avisos. Ícones: `<id>.resourcePath = $(<id>.resourcePath);resources-iconNN` (40 px usa `resources/`); apagar `resources-fr265/`, `-vivoactive5/`, `-vivoactive6/`. `excludeAnnotations` por aparelho substitui a base: pontos à esquerda em quem tem UP/DOWN; ~~sons só nos Forerunner~~ (substituído: ver "Decisões 1.2.0").
- Quantidades rápidas: `K_QUICK` = 40 (até 6 valores em ml; ausente = padrão da unidade; grava só ao editar); garrafa favorita continua em `K_BOTTLE`. Ajustes → Quantidades, reusando o picker.
- Lista "Hoje": `K_LOG` = 41 substitui `K_UNDO` (até 30 registros, cada um `minuto×65536 + ml`; minuto 1440 = desconhecido); `K_TOTAL` continua a fonte da verdade; diferença vira linha "Antes" não apagável; apagar grava lista → total, `uncountToday`, `publish`, `K_LAST_LOG` = registro restante mais novo. Desfazer = apagar o mais recente. Medalhas não se perdem. Esquema v6 com migração idempotente.
- Dias ativos `K_NOTIF_DAYS` = 42 (7 bits, ausente = todos) e `K_PAUSE_DAY` = 43 (vale só hoje), em `Reminder`; passo 1b na ordem de decisão (nada e sem gravar); **noturna e pós-treino também respeitam**; máscara vazia = lembretes desligados; glance "Pausado hoje" / "Próximo: <dia> 8:00".
- **"Adiar" não entra**: o background não recebe ações de notificação e o app teria de abrir e fechar; "Mais tarde" (dispensar) já adia um intervalo. O 2º botão da notificação passa a ser **"+ copo pequeno"** (1ª quantidade rápida), que já abre o app e registra.
- Glance: o sistema não mostra o nome do app; título tenta `AppName` em `FONT_GLANCE` → `FONT_XTINY` → `AppNameShort` (glance) → sem título (valor e barra centralizados). Nunca cortar letras.
- Specs v1.1.0: 12-today-log (lista Hoje no lugar de "Desfazer", último item do menu Adicionar), 13-quick-amounts (Ajustes → Quantidades, 1–6 valores), 09/10 atualizadas. Decisões do comandante: quantidades padrão 200/250/300/500/750/1000 ml e 8/12/16/20/24/32 oz; glance sem título centraliza na vertical; nomes dos dias pelo `Gregorian` (fallback: 7 strings).
- **Status 2026-12-10:** v1.1.0 implementada. 66 ids (79 builds com variantes) compilam com `-e -l 3 -w -r` sem avisos (`dist/WaterReminder-1.1.0.iq`); 42 testes passam (fr255, fr255s, venu445mm); 116 strings × 6 idiomas (+ `LogTitle`, − `AddUndo`). Store esquema v6. Memória (`--build-stats`): app 62,8 KB, background 8,1 KB, glance 11,8 KB. Sons por família no jungle: só Forerunner com som; fēnix/epix/MARQ/D2/Descent/Enduro/Instinct com pontos à esquerda e sem som. Regras de altura de fonte usam a tinta do glifo (`Ui.ink`). Nomes dos dias vêm abreviados do sistema, localizados. Verificações em andamento.
- **Correções pós-verificação (2026-12-10; relatórios docs/tests/v1.1.0.md, docs/audits/*-v1.1.0.md, docs/reviews/1.1.0.md e beta):**
  - "Dias ativos" usa `CheckboxMenu` (travava com Menu2) e recusa desmarcar o último dia.
  - `instinctcrossoveramoled` sai nesta versão, porque os ponteiros físicos cobrem o centro da tela; o manifest fica com **65 ids**.
  - Glance em tela redonda: o título usa a caixa de 8% a 66% da largura (pior caso medido, com o glance no topo); estado e pausa usam 85% centralizados. Na prática aparece "Water" ou fica sem título; conferir no relógio real.
  - Nunca chamar `Menu2.setFocus(0)`, porque rola o menu no va6/Venu 4; usar `MenuUtil.focus`.
  - **O pós-treino ignora os dias ativos** e respeita desligado, pausa, DND e sono. A noturna continua respeitando os dias ativos.
  - "Pausar hoje" fica escondido com os lembretes desligados.
  - Quantidades: item "Nova quantidade"; duplicatas bloqueadas.
  - Lista Hoje: o título mostra o total quando cabe; a linha "Antes" virou "Sem horário".
  - Segurança M1–M4 aplicados (M5 não).
  - Resultado: 78 builds sem avisos; 42 testes; 116 strings × 6 idiomas; app 63,7 KB, background 8,1 KB, glance 11,9 KB.
- **Publicada no GitHub em 2026-12-10:** PR #4 (squash `66e13a4`), tag e Release `1.1.0`. Pacote `dist/WaterReminder-1.1.0.iq` (fora do git). **Falta o usuário enviar o pacote à loja** com os textos de `docs/store/listing.md` (seção 1.1.0). Depois, testar no relógio real.
**Candidato pós-1.1.0 (pedido do usuário, 2026-12-10):** escolha das melodias **dentro do app** (meta, recorde, medalha) em Ajustes → Sons, com prévia e "Sem som" (`Attention.playTone` com tons do sistema ou `ToneProfile` próprio). O som do lembrete (notificação) **não** é controlável pelo app (segue os alertas do relógio). Especialista deve validar som nos alto-falantes e quais famílias têm alto-falante (fēnix?).
**Versão 1.2.0 (decisão do usuário, 2026-12-10):** só **escolha das melodias** (o candidato acima). Ficaram de fora desta versão: mais relógios (Venu X1, Instinct mono, Instinct Crossover), mais idiomas e o pedido de avaliação. Começar pelo parecer do `connectiq-specialist` (alto-falante por família, `playTone`/`ToneProfile`, memória) e seguir o fluxo normal.
**Parecer técnico 1.2.0** (`docs/sounds-1.2.0.md`): som do lembrete não é controlável; os 63 ids menos `vivoactive5`/`vivoactive6` têm `playTone`/`ToneProfile`; Menu2 não tem evento de foco (prévia só ao selecionar); relógios com alto-falante (fēnix 8, FR570/970, Venu 3/4…) não tocam `ToneProfile` (fórum); FR165 pode ter `TONE_*` mudo. Chaves 44–46.
**Decisões 1.2.0 (2026-12-10):**
- Usuário: **sons em todos os relógios, menos vívoactive 5/6** (substitui "sons só nos Forerunner"); padrões = melodias próprias (meta Fanfarra, recorde Vitória, medalha Sino) onde houver `Caps.CUSTOM_TONES`, Clássico nos demais.
- Comandante: `Caps.CUSTOM_TONES` (build, desligado por padrão; ligado só nos aparelhos que o parecer marca como seguros). Lista por evento: Sem som, Clássico, Alerta, Pássaro (+ 4 melodias próprias ≤ 1 s com `CUSTOM_TONES`). Um Menu2 por evento: selecionar toca, grava e fica no menu. Sai o interruptor "Sons do app": migração v6→v7 (`K_SOUNDS` desligado → Sem som nos três; `K_SOUNDS` fica até migrar). `K_TONE_GOAL`=44, `K_TONE_BEST`=45, `K_TONE_MEDAL`=46, ids estáveis (0 Sem som, 1–3 sistema, 10–13 próprias), inválido = padrão do build. Eventos respeitam `tonesOn` e Não perturbe; a prévia toca sempre (ação explícita); com os tons do relógio desligados, a tela Sons avisa. Sem checagem de treino (app em primeiro plano). Teste `DOTS_LEFT == SOUNDS` será revisto.
**Status 1.2.0 (2026-12-10):** implementada. 78 builds com `-e -r -l 3 -w` sem avisos (`dist/WaterReminder-1.2.0.iq`); 44 testes passam (fr255, fr255s, venu445mm, vivoactive6); 132 strings × 6 idiomas (+ `SetSounds`, `SoundsOn/Off`, `SoundsMuted(Sub)`, `SoundGoal/Best/Medal`, `SoundChosen`, `Tone*`; − `SetAppSounds`). Store esquema v7, próxima chave livre 47; `K_SOUNDS` apagada após migrar. `CUSTOM_TONES` em 25 ids (fr165/165m, fr255 família, fr265/265s, fr955, fr965, fēnix 7, epix 2/2 Pro, marq2, marq2aviator, d2mach1). Novo `SoundsMenu.mc`. Memória: app 67,2 KB, background 8,2 KB, glance 12,0 KB. Decisões do programador: migração grava Sem som só nas chaves ausentes; DND silencia só o som (vibração segue o ajuste Vibração); `Feedback.play` com try/catch (fica mudo se o aparelho recusar); sem debounce de prévia até o teste real. Verificações em andamento.
**Correções pós-verificação 1.2.0 (2026-12-10; docs/audits/*-v1.2.0.md, docs/reviews/1.2.0.md, docs/tests/v1.2.0.md):** M1–M3 da segurança (null-safe em `tonesOn`/`doNotDisturb`; `has :ToneProfile` senão `TONE_SUCCESS`; `K_SOUNDS == false` ainda gravado vale Sem som), chave 44–46 presente e inválida é regravada com o padrão (ausente fica ausente), `Feedback.melody(k)` só na hora de tocar, `ToneMenu` virou `SoundsMenu.openTone`. Venu 4: botão de cima não seleciona no Menu2 (nativo; spec corrigida). "Symbol Not Found" no simulador sem causa no código: conferir no relógio real. App 67,3 KB; 44 testes.
**Depois da avaliação do beta (2026-12-10):**
- Usuário: **relógios que não tinham som na 1.1.0 (não Forerunner) começam em Sem som** nos três eventos; a opção fica em Ajustes → Sons e é citada nas novidades. Forerunner seguem com as melodias novas.
- Comandante: rótulos dos eventos mais claros ("Meta batida", "Novo recorde", "Medalha", dentro de 12 caracteres); marcação "Em uso" no lugar de "Selecionado"; aviso de tons desligados vai para o **fim** do submenu (foco começa em Meta) com texto que diga que são os tons do relógio; "Tons desativados"/"Tonos desactivados" se couber. Nomes dos sons ficam (a prévia explica).
- Usuário (pesquisa de mercado): **textos da loja na 1.2.0** (FAQ "Por que não recebi lembrete?", argumentos "não acorda de madrugada / calado no treino / não lembra logo após registrar", linha pedindo avaliação sem incentivo); **1.3: "Por que não lembrou?" (A1) e convite de avaliação com QR na tela Versão (A2)**. "Hydration" no título da loja: não.
- **Feito (2026-12-10):** `Caps.SOUND_DEFAULT_ON` (build; ligado só nos Forerunner); aviso de tons no fim do submenu; strings do beta nos 6 idiomas (eventos "Meta batida"/"Novo recorde"/"Medalha", "Em uso"; 9 títulos com exatamente 12 caracteres: conferir no fr255s); `docs/store/listing.md` com descrição 1.2.0 (FAQ, argumentos, pedido de avaliação; todas ≤ 3950 caracteres) e novidades 1.2.0. 78 builds sem avisos; 44 testes (fr255, fenix847mm, venu445mm, vivoactive6); 132 strings × 6 com paridade; app 64,3 KB / background 7,7 KB / glance 11,4 KB (medidos com `-r`).
**Publicada no GitHub em 2026-12-10:** PR #6 (squash `da08dea`), tag e Release `1.2.0`. Pacote `dist/WaterReminder-1.2.0.iq` (fora do git). Falta o usuário enviar à loja com a seção 1.2.0 de `docs/store/listing.md`.
**Pesquisa de mercado 2026-12-10** (`docs/market/2026-12-10-top1.md`): API da loja devolve 404 para a nossa página (provável aprovação pendente). Lista priorizada de melhorias apresentada ao usuário; nada decidido ainda.
**Fica para o usuário decidir:** pedido de avaliação no relógio (`makeReviewTokenRequest`/`startUserReview`): o sistema fala com a loja, o que pode conflitar com a promessa "nunca se conecta". Não implementar sem decisão.

## Publicação (Connect IQ Store e GitHub)
- Projeto **novo e oficial**, sem vínculo com o teste anterior (página "Water Reminder - Testing" na loja e código antigo no GitHub): não herdar ID de app, versão, dados nem histórico daquele projeto (decisão do usuário, 2026-12-09).
- **Loja**: publicar como app novo com o ID atual do `manifest.xml`; primeira versão pública **1.0.0** (atualizar `VERSION` em `SettingsMenu.mc` na hora da publicação). Antes de publicar: Etapa 3 concluída e teste no relógio real.
- **GitHub**: https://github.com/Vicjun22/water-reminder_monkey-c. Usuário autorizou (2026-12-09): commit incluindo CLAUDE.md e `.claude/agents/` e `push --force` no `master` substituindo o projeto de teste — **só depois da Etapa 4 concluída e compilando**. Repositório local já iniciado com o remote `origin`. Tags (formato do usuário, sem "v"): a versão do código no push da Etapa 4 (`0.4.2`, após as correções das auditorias); `1.0.0` na versão enviada à loja. O usuário apagou a tag `1.0` antiga e removeu o app de teste da loja (2026-12-09).
- **Repositório profissional e protegido** (pedido do usuário, 2026-12-09; aplicar junto com o push da Etapa 4, via `gh` instalado em `C:\Program Files\GitHub CLI\gh.exe`, login feito pelo usuário):
  - Licença: **todos os direitos reservados** (código visível, sem permissão de cópia, modificação ou redistribuição).
  - Arquivos: LICENSE, CHANGELOG.md, CONTRIBUTING.md, SECURITY.md, CODEOWNERS, templates de issue (bug, sugestão) e de PR, em PT-BR.
  - Configurações: descrição e tópicos; Wiki e Projects desligados; só squash merge; apagar branch após merge.
  - Proteção (**depois** do push --force inicial): ruleset no `master` bloqueando force push e exclusão e exigindo PR (dono pode contornar); ruleset de tags bloqueando alteração e exclusão; nenhum colaborador.
  - Releases: `0.4.2` (pré-lançamento) e `1.0.0` (versão da loja) com notas.
  - CI simples no GitHub Actions: validar XML e paridade das chaves das strings nos 3 idiomas.
  - **Feito em 2026-12-09**: commit `a293be4` com push --force no `master`; tag e Release `0.4.2` (pré-lançamento); descrição, 8 tópicos, Wiki/Projects/Discussions off, só squash, apagar branch após merge; reporte privado de vulnerabilidades ligado; rulesets ativos "Proteger master" (sem exclusão, sem force push, PR com 1 aprovação de code owner, check `strings` obrigatório) e "Proteger tags de versão" (sem criar/alterar/apagar tags), ambos com bypass para administradores do repositório (o dono). Único colaborador: Vicjun22. CI "Validar textos" passou.
  - **Daqui em diante** mudanças no `master` exigem PR com o check `strings` passando; novas tags só pelo dono.
  - **2026-12-09**: a pedido do usuário, o ruleset "Proteger master" passou a exigir **0 aprovações** (o dono não pode aprovar o próprio PR). Fluxo: branch → PR → CI → merge normal (sem `--admin`; contornar regras é sempre decisão do usuário) → tag + Release. O README segue o padrão dos outros projetos do usuário (PT-BR; Objetivo, Funcionalidades, Tecnologias em tabela, Desenvolvimento, organização do repositório, Contribuição, Contato). Nunca commitar a chave de desenvolvedor (`.gitignore` cobre).

## Dados e atualizações (regra permanente)
- Atualizar o app **nunca** apaga ou reinicia dados do usuário: total do dia, meta, peso, sequências, notificações e demais ajustes permanecem.
- `Store` tem versão de esquema; toda mudança de formato vem com migração da versão anterior e teste. Chave nova sempre com valor padrão seguro; chave antiga só é removida depois de migrada.
- Dados inválidos são corrigidos para o padrão daquele campo, sem apagar os outros.

## Extensibilidade (regra permanente)
- **Novo aparelho:** adicionar o ID no `manifest.xml` e, se o ícone tiver outro tamanho, uma pasta `resources-<id>/drawables/`. Nenhum código pode depender de resolução, ID de aparelho ou existência de teclas/touch específicos: usar `dc.getWidth()`, `System.getDeviceSettings()` e checagem de capacidade (`has`).
- **Novo idioma:** adicionar o código em `<iq:languages>` e uma pasta `resources-<lang>/strings/strings.xml` com as mesmas chaves. Nenhuma lógica depende do idioma.
- O passo a passo fica em `docs/extending.md`.

## Equipe de agentes
A sessão principal é o comandante: distribui tarefas, junta resultados e conversa com o usuário. Subagentes não chamam outros subagentes.

| Agente | Papel |
|---|---|
| `connectiq-specialist` | Limites e APIs da plataforma; consultar antes de desenhar ou programar |
| `screen-designer` | Layout em tela redonda, zona segura, navegação por botão e touch |
| `illustrator` | Ícone do app, ícones de conquistas e streak |
| `programmer` | Implementação em Monkey C |
| `localization` | Traduções EN/PT/ES e tamanho dos textos |
| `tester` | Simulador: cada aparelho × idioma, casos de borda |
| `performance-auditor` | Memória, bateria, frequência de redesenho |
| `security-jarvis` | Permissões mínimas, integridade dos dados, nenhuma conexão |
| `beta-user` | Usuário crítico: usabilidade e clareza |
| `market-analyst` | Concorrentes, avaliações, lacunas de mercado e argumentos da loja |
| `code-reviewer` | Código limpo (legibilidade, duplicação, código morto), pesando clareza contra o custo de memória; relatórios em `docs/reviews/` |

Modelos (decisão do comandante, 2026-12-10, para poupar o limite sem perder qualidade onde importa): `beta-user` e `market-analyst` usam **Sonnet**; os demais usam o modelo da sessão.

## Fluxo de trabalho
1. Especialista Connect IQ valida a viabilidade da funcionalidade.
2. Designer e Localização definem telas e textos.
3. Ilustrador entrega os recursos visuais necessários.
4. Programador implementa.
5. Tester, Performance, Segurança e Revisor de código verificam.
6. Beta crítico avalia a experiência.

## Estrutura do projeto (prevista)
```
manifest.xml
monkey.jungle
source/            código Monkey C
resources/         strings (eng), drawables, layouts, settings
resources-por/     strings em português
resources-spa/     strings em espanhol
docs/              especificações de tela, relatórios de teste e auditoria
```

## Decisões de texto
- Nome do app "Water Reminder" em todos os idiomas (marca escolhida pelo usuário).
- Sem separador de milhar na Etapa 1 ("1250 / 2500 ml"): fontes numéricas podem não ter o glifo. Revisitar quando houver litros/decimais.
- Limites (pior caso 260×260): título de menu ≤ 12 caracteres, item ≤ 14, Confirmation ≤ 32. Por isso "Ajustes" (PT/ES) e "Beber água" (PT).
- Especificações de tela em `docs/screens/`; strings em `docs/strings.md`.
