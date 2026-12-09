# Teste de navegação — WaterReminder 0.4.0

Data: 2026-12-09. Tester. Motivo: o usuário relatou "a navegação está com bug" no FR255 (sem detalhes).

## O que foi executado (e o que não foi)

| Item | Resultado |
|---|---|
| Compilar `-l 3 -w` para fr255, fr255m, fr265, vivoactive5, vivoactive6 | BUILD SUCCESSFUL nos 5, sem avisos |
| Testes unitários (`-t`, fr255, `monkeydo ... /t`) | 26 testes, 26 PASS |
| `monkeydo` fr255 e vivoactive6 | Abriram sem erro no console. Os dois sobem no **glance** (simulador em oz: "0 / 85 oz") |
| Entrada no simulador (START, UP, DOWN, BACK, toque) | **Não executado.** Tentei mandar clique e tecla para a janela do simulador por mensagens do Windows (PostMessage, sem roubar o foco do usuário), mas o simulador ignorou. Não usei SendInput porque isso tomaria o mouse e o teclado do usuário. Por isso nada passou do glance, e a matriz aparelho × idioma ficou sem execução |
| Grafo de navegação e bugs | Análise estática de `source/*Delegate*.mc`, `*Menu*.mc`, `*View*.mc`, `WaterReminderApp.mc` e de `simulator.json` de cada aparelho (SDK Devices), comparando com as specs `docs/screens/01–11` |

Observação que vi no simulador (fora de navegação): no glance do vivoactive6, o título aparece cortado na borda direita ("Water Reminde…"). Vale conferir em 10-glance.

## Mapa de teclas do SDK (simulator.json)

| Aparelho | enter | up | menu | down | esc |
|---|---|---|---|---|---|
| fr255 / fr255m / fr265 | onSelect, **sem** isHold | previousPage | onMenu, isHold na **mesma** tecla UP | nextPage | onBack |
| vivoactive5 | onSelect (botão de cima), sem isHold | — | onMenu, isHold na tecla de baixo | — | onBack (baixo) |
| vivoactive6 | onSelect (cima) | — | **não existe** | — | onBack (baixo) |

Para o B1 importa isto: só as teclas que têm uma ação de segurar (UP→MENU nos FR e esc→MENU no va5) obrigam o sistema a esperar a tecla ser solta antes de decidir o comportamento. A tecla enter não tem ação de segurar em nenhum dos aparelhos, então nada obriga o `onSelect` dela a chegar depois do `onKeyReleased`.

## Grafo de navegação (tela × tecla → destino)

FR = fr255/fr255m/fr265 (botões). va = vivoactive5/6. "Pilha" = views abaixo.

| Tela (pilha) | START / enter | UP / swipe ↓ | DOWN / swipe ↑ | MENU | BACK / swipe → | Toque | Segurar |
|---|---|---|---|---|---|---|---|
| Principal (—) | curto: push **Adicionar** (MainDelegate.onSelect:174-178, depende de onKeyReleased antes, ver B1). 0,5–1,5 s: cancela | nada | push **Opções** | push **Opções** | no aviso de 2 s: desfaz; fora dele: sai do app | centro ≤0,6r: Adicionar; "Mais" (y≥75%): Opções; no aviso, y≥62%: desfaz | START 1,5 s ou onHold: +garrafa e aviso |
| Adicionar (Principal) | item: soma e pop → Principal (aviso). Personalizado: push picker. Desfazer: pop → "-N" | foco ↑ | foco ↓ | nada | pop → Principal | item | — |
| Picker Personalizado (Adicionar, Principal) | confirma: soma e **2 pops** → Principal | +passo | −passo | nada | pop → Adicionar | check/número: confirma; metades: ± | — |
| Opções (Principal) | Meta: push submenu Meta; Conquistas: push; Ajustes: push | foco | foco | nada (Menu2) | pop → Principal | item | — |
| Meta (Opções…) | Por peso / Manual: push picker | foco | foco | — | pop → Opções (sub-rótulos atualizados) | item | — |
| Picker peso / manual (Meta…) | confirma, salva e pop → **Meta** | + | − | nada | pop → Meta sem salvar | zonas | — |
| Conquistas (Opções…) | nada | nada | nada | nada | pop → Opções | nada | — |
| Ajustes (Opções…) | Lembretes: push; Garrafa: push picker; toggles alternam; Zerar hoje: push Confirmation; Versão: nada | foco | foco | — | pop → Opções | item | — |
| Confirmation Zerar (Ajustes…) | nativo (Sim/Não) e o sistema fecha | nativo | nativo | — | fecha | nativo | — |
| Picker garrafa (Ajustes…) | salva e pop → Ajustes (sub-rótulo atualizado) | + | − | nada | pop → Ajustes | zonas | — |
| Lembretes (Ajustes…) | Ligados: alterna; Modo: push submenu; Início/Fim: push picker; Intervalo: push submenu | foco | foco | — | pop → Ajustes | item | — |
| Submenu Modo / Intervalo (Lembretes…) | salva e pop → Lembretes (itens 3–5 aparecem ou somem em onShow) | foco | foco | — | pop sem mudar | item | — |
| Picker Início/Fim (Lembretes…) | salva e pop → Lembretes | + | − | nada | pop → Lembretes | zonas | — |

Contagem de pilha: todo `pushView` tem um único `popView` correspondente, exceto o picker Personalizado, que faz 2 pops de propósito (spec 02). Não achei view duplicada, `switchToView` (não há nenhum no código), menu que reabre em vez de voltar, nem tela que ignore BACK. O foco dos menus se mantém ao voltar (a mesma instância de Menu2). O menu Adicionar é recriado a cada abertura com foco 0, como pede a spec 02.

## Bugs, por gravidade

### B1 — CRÍTICO (provável no FR255; não confirmado no simulador): START curto na principal pode não fazer nada
- **Aparelhos:** todos pelo botão START/de cima. No **fr255/fr255m** não existe outro caminho para Adicionar água, porque não há toque. Com isso ficam inacessíveis as quantidades rápidas, Personalizado e Desfazer pelo menu. Sobra só o atalho de segurar.
- **Passos:** abrir o app (sair do glance) e, na principal, apertar e soltar START rápido (< 0,5 s).
- **Esperado:** abre Adicionar água (spec 01:91).
- **Obtido (pela lógica do código):** nada acontece se o sistema entregar o `onSelect` antes do `onKeyReleased`, seja no momento de apertar, seja ao soltar antes do released.
- **Causa:**
  - `MainDelegate.mc:120-123`: o `onKeyPressed(ENTER)` chama `holdStart()`, e a partir daí `isHolding()` fica verdadeiro.
  - `MainDelegate.mc:167-169`: o `onSelect` devolve `true` (engole a tecla) enquanto `isHolding()` for verdadeiro.
  - `MainDelegate.mc:174-178`: o menu só abre se `_shortPressAt` já tiver sido gravado. Quem grava é o `onKeyReleased` (`:137-138`).
  - Ou seja, só funciona na ordem pressed → released → onSelect. Nenhuma ordem é garantida: a doc do SDK (`InputDelegate.onKey`: "pressed and released") não diz a ordem relativa ao `onKeyReleased`, e o `simulator.json` não dá isHold para enter.
- **Evidência de inconsistência no próprio código:** `GoalPickerDelegate.mc:554-576` foi escrito para aceitar `onSelect` com a tecla ainda apertada (`_enterDown`) **ou** logo depois de soltar. Ou seja, o programador previu as duas ordens no picker, mas não na principal. A suspeita do beta-user é **confirmada pelo código**. Ela não foi reproduzida no simulador porque não consegui mandar entrada.
- **Correção sugerida:** tornar a principal independente da ordem dos eventos:
  1. No ciclo de uma pressão de ENTER, guardar dois sinais: "solto em HOLD_PRESSED" (vem do `onKeyReleased`) e "onSelect recebido". O `onSelect` sempre devolve `true` durante o ciclo.
  2. Chamar `openAddWater()` quando o **segundo** dos dois chegar.
  3. Se o `onSelect` nunca chegar, abrir a partir do `onKeyReleased` depois de uma janela curta.
  4. Validar a ordem real com um `System.println` temporário nos três handlers, no simulador e no FR255.

### B2 — ALTA: depois do atalho de segurar, BACK quase nunca desfaz
- **Aparelhos:** todos. No fr255/fr255m, BACK é o único jeito de desfazer na tela.
- **Passos:** segurar START por cerca de 2,5 s, soltar e apertar BACK logo em seguida.
- **Esperado:** BACK desfaz durante os 2 s do aviso (spec 01:58).
- **Obtido (pela lógica):**
  - O aviso começa a contar em 1,5 s, quando a água é somada (`MainView.mc:185-186, 347-352`). Ele termina em 3,5 s.
  - Ao soltar a tecla, `MainDelegate.mc:139-141` engole as entradas por 1 s, e `onBack` (`:250`) cai nessa janela primeiro.
  - Soltando em 1,6 s, sobram só 0,9 s para desfazer. Soltando em 2,5 s ou mais, desfazer com BACK fica impossível: o BACK é ignorado e, depois de 3,5 s, **sai do app**.
  - O mesmo vale para o toque longo: `onRelease` (`:222-226`) engole 1 s, e o desfazer por toque passa por `swallowed()` (`:184`).
- **Correção:** depois de HOLD_DONE, engolir só o próximo `onSelect` e não o BACK/toque de desfazer. Outra opção é reiniciar o timer do aviso quando a tecla for solta.

### B3 — MÉDIA (robustez, aparelhos com toque): a principal pode travar se o `onRelease` não chegar
- **Causa:** `MainDelegate.mc:215` liga `_touchHold`, e só `onRelease` (`:222-227`) desliga. Enquanto ele estiver ligado, `swallowed()` (`:153`) bloqueia START, toque, swipe, MENU e **BACK**, e o usuário não consegue sair do app. Não há limite de tempo, ao contrário do `SKIP_KEY_MAX_MS` usado para as teclas.
- **Aparelhos:** fr265, va5, va6. Acontece se o sistema converter o fim do toque longo em swipe ou arrasto. Não verificado.
- **Correção:** dar ao `_touchHold` o mesmo tempo máximo que `_skipKey` tem (3 s).

### B4 — MÉDIA (só no relógio real): segurar o botão de cima nos vívoactive
- O `simulator.json` do va5 e do va6 só tem enter, esc e (no va5) menu. O simulador **não modela** a função de sistema do botão de cima (controles/energia). Por isso o simulador não consegue dizer se segurar 1,5 s (spec 01:92) entra em conflito com o sistema.
- Se o sistema abrir o menu de controles antes de 1,5 s, o `onHide` cancela a prévia (`MainView.mc:129-138`) e nada é somado. Se abrir depois, a água é somada e o menu de controles aparece por cima.
- **Mitigação já presente:** o toque longo (`onHold`) faz a mesma coisa. **Precisa ser validado no va5 e no va6 reais.** Se houver conflito, a spec 01 deve tirar o "segurar botão de cima" dos vívoactive e deixar só o toque longo.

### B5 — BAIXA: entradas ignoradas por 1 s depois de cancelar o segurar ou pular uma animação
- `MainDelegate.mc:141` e `:117/:132/:160` fazem o mesmo `_swallowUntil` engolir também START, DOWN e MENU, não só BACK. Um START dado logo depois de soltar entre 0,5 e 1,5 s é ignorado sem nenhum retorno visual.
- A spec 01:61 só pede essa proteção para o BACK duplo.

### B6 — BAIXA (depende da ordem dos eventos; aparelhos com toque): o picker pode confirmar com um toque
- `GoalPickerDelegate.mc:561-576`: se o picker foi aberto pelo botão de cima a partir de um Menu2 que seleciona ao apertar, o soltar da tecla chega ao picker e grava `_enterUpAt`. Um toque nas metades ± em menos de 1 s, se gerar `onSelect` antes de `onTap`, **confirma** em vez de ajustar.
- **Correção:** zerar `_enterUpAt` quando não houver `_enterDown` anterior, ou seja, aceitar o soltar só depois de um apertar recebido pelo próprio picker.

### B7 — DOC: specs 04 e 05 dizem que confirmar volta para Opções
- `04-goal-weight.md:64` e `05-goal-manual.md:51` dizem isso. O código volta para o submenu **Meta** (`GoalPickerView.mc:154`; pilha Opções → Meta → picker), como diz `03-options-menu.md:28`. O código está certo, as specs 04/05 estão desatualizadas.

## Conferido sem problema (pelo código)
- O BACK de todas as telas volta exatamente um nível. O picker Personalizado volta duas, como pede a spec.
- MENU (segurar UP) dentro de picker e de Conquistas é consumido sem ação.
- No va6 (sem MENU) existe swipe para cima e o toque em "Mais".
- No aviso, a faixa y≥62% só desfaz (spec 01:98).
- Os ids dos enums (OptionId, SettingId, NotifId) não colidem dentro do mesmo delegate. O OptionsDelegate é compartilhado por Opções e Meta, com ids distintos.
- O NotifMenu adiciona e remove Início, Fim e Intervalo em onShow, e o foco fica em Modo.
- Durante a animação, qualquer tecla a pula e é consumida até ser solta (`_skipKey`), sem ação dupla.

## Sem testar, e por quê
- **Toda a matriz aparelho × idioma (EN/PT/ES) de layout e fluxo:** o simulador não aceitou entrada automática e só exibiu o glance.
- **Ordem real de onKeyPressed, onSelect e onKeyReleased** (decide B1 e B6): precisa de um probe com `System.println` no simulador e no FR255 real, com uma pessoa apertando os botões.
- **Conflito de segurar o botão de cima com o sistema nos va5/va6** (B4): só no relógio real.
- **Perda de `onRelease` depois de `onHold`** (B3): só com toque real ou manual no simulador.
- **Dois `popView` seguidos** no picker Personalizado: o código é aceito, mas a transição não foi vista.
- **Notificação com botão "+garrafa"** abrindo o app: precisa de evento temporal disparado no simulador e de relógio real.
