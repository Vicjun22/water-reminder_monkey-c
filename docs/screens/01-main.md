# 01 — Tela principal (Etapas 1–3)

## Objetivo
Mostrar de relance quanto foi bebido hoje, a meta, o progresso (anel) e a sequência de dias. Ponto de partida para adicionar água (menu ou atalho), desfazer a última adição e abrir as opções.

## Esboço

```
            .-~~~~~~~~~~-.          <- anel (trilho + arco a partir das 12 h)
        .-~   Sequência   ~-.       y=19%  StreakLabel        XTINY  TEXT_2
      /        5 dias        \      y=29%  StreakDaysMany     SMALL  STREAK
     |                        |
     |         3500           |     y=44%  total hoje         NUMBER_MEDIUM  TEXT
     |                        |
     |       / 2500 ml        |     y=60%  "/ meta unidade"   SMALL  TEXT_2
      \     140% da meta     /      y=71%  linha de estado    (ver tabela)
        '-.     Mais      .-'       y=82%  HintMore / UndoHint XTINY
            '-.  v   .-'            y=89%  seta da dica       TEXT_2
                ~~~~
```

## Elementos

Todos centralizados em x = 50%. Anel conforme 00-design-system (raio útil do texto 0,89r). Unidade (`UnitMl`/`UnitOz`) conforme 11-units.

| Elemento | y (centro) | Fonte | Cor | Conteúdo | Largura máx. |
|---|---|---|---|---|---|
| Rótulo da sequência | 19% | XTINY | TEXT_2 | `StreakLabel` | 55% |
| Valor da sequência | 29% | SMALL | STREAK | `StreakDaysOne` / `StreakDaysMany` | 71% |
| Total de hoje | 44% | NUMBER_MEDIUM (5 dígitos → NUMBER_MILD) | TEXT | valor real, sem teto (até `TOTAL_MAX`) | 80% |
| Meta | 60% | SMALL | TEXT_2 | `"/ " + meta + " " + unidade` | 85% |
| Linha de estado | 71% | ver "Linha de estado" | | | 72% |
| Dica / desfazer | 82% | XTINY | TEXT_2 | `HintMore` (normal) ou `UndoHint` (durante o aviso) | 52% |
| Seta da dica | 89% | — | TEXT_2 | triângulo para baixo, largura 5%, altura 2,5%; **oculta durante o aviso** | — |

### Sem teto
- Texto mostra o valor real: "3500 / 2500 ml". Percentual = `floor(total × 100 / meta)`, sem limite (ex. "140% da meta").
- Anel: `p = min(total / meta, 1)`; total ≥ meta → círculo inteiro SUCCESS. Nada é bloqueado depois da meta: START, toque e atalho funcionam sempre.
- Só existe o limite técnico `TOTAL_MAX` (99999 ml): a adição que passaria dele soma só até ele; o aviso mostra o que entrou de fato.

### Linha de estado (y = 71%), por prioridade

| Estado | Fonte | Cor | Conteúdo |
|---|---|---|---|
| Aviso de adição (2 s) | MEDIUM | SUCCESS | `"+" + N + " " + unidade` |
| Desfeito (1 s) | MEDIUM | TEXT_2 | `"-" + N + " " + unidade` |
| Prévia do atalho (segurando) | MEDIUM | TRACK | `"+" + garrafa + " " + unidade` |
| Dica da 1ª abertura | TINY (fallback XTINY) | WATER | `HintHold` (`$1$` = `garrafa + " " + unidade`) |
| Normal, total < meta | TINY | WATER | `pct + "% " + MainOfGoal` |
| Normal, total ≥ meta | TINY | SUCCESS | `pct + "% " + MainOfGoal` (ex. "140% da meta") |

`GoalReached` não aparece mais nesta linha: fica só na animação (07).

## Aviso de desfazer imediato

Após **toda** adição (menu, Personalizado, atalho, notificação):
- Linha 71%: `+N ml` em SUCCESS; linha 82%: `UndoHint` ("BACK desfaz") em TEXT_2; seta oculta. Timer único de 2 s.
- Durante os 2 s: **BACK** ou **toque na faixa y ≥ 62%** desfaz essa adição. Mostra `-N ml` (TEXT_2) por 1 s, sem vibração, e volta ao normal. A adição sai também da pilha de desfazer (02).
- Fora do aviso (inclusive durante o `-N ml`), BACK sai do app como sempre.
- Outra adição durante o aviso reinicia os 2 s com o novo N (desfaz só a última).
- Se a adição disparou animação (07), o aviso aparece **depois** da animação. Como a tecla que pula a animação é consumida e há a janela de 1 s (`SWALLOW_MS`), um BACK duplo para sair não desfaz por engano.
- Desfazer não repete animação nem vibração de meta no mesmo dia; se o total voltar abaixo da meta, anel e cor voltam ao estado anterior (sequência recalculada pela lógica, ver 02).

## Atalho: segurar 1,5 s

Valor = **garrafa favorita** (06, padrão 500 ml). Timer em `onKeyPressed`/`onKeyReleased`:

| Tempo segurando START | Efeito |
|---|---|
| soltar < 0,5 s | pressão curta: abre Adicionar água (02) |
| 0,5 s | prévia `+N ml` em TRACK na linha 71% (1 redesenho) |
| soltar entre 0,5 e 1,5 s | cancela: não soma, não navega, linha volta ao normal |
| 1,5 s | soma, vibra, mostra o aviso de desfazer. Soltar depois não navega (ignorar o `onSelect`) |

Touch: toque longo (`onHold`) em qualquer ponto soma direto (o sistema decide o tempo; sem prévia).

## Dica do atalho (1ª abertura)

- Chave nova `K_TIP_HOLD` (Boolean, padrão falso; migração: usuário antigo também vê uma vez).
- Enquanto falsa: a linha 71% mostra `HintHold` no lugar do percentual. Some (e a chave vira verdadeira) na primeira adição por qualquer caminho ou ao sair do app. Sem timer.

## Virada da meia-noite com o app aberto

- Timer one-shot até a próxima meia-noite + 2 s (o mesmo `Timer` da view; rearmado ao terminar aviso/animação/prévia). `onShow` confere o dia; `onHide` para o timer.
- Ao virar: total 0, anel vazio, percentual 0%, sequência recalculada, pilha de desfazer limpa, aviso/prévia em curso cancelados. 1 redesenho, sem vibração.

## Navegação

| Ação | FR255 / FR255m / FR265 | vívoactive 5 / 6 (botões) | Touch (FR265, vívoactive) |
|---|---|---|---|
| Abrir **Adicionar água** (02) | START (curto) | botão de cima (curto) | toque no centro (≤ 0,6r), fora do aviso |
| **+garrafa direto** | segurar START 1,5 s | segurar botão de cima 1,5 s | toque longo em qualquer ponto |
| **Desfazer** (só durante o aviso de 2 s) | BACK | botão de baixo | toque em y ≥ 62% |
| Abrir **Opções** (03) | DOWN ou MENU | MENU = segurar botão de baixo (só va5) | swipe para cima **ou toque em "Mais"** (y ≥ 75%, \|dx\| ≤ 30%; já em `MainDelegate.onTap`) |
| Sair do app | BACK (fora do aviso) | botão de baixo | swipe para a direita |
| UP (FR) | sem ação | — | — |

Durante o aviso, o toque na zona do centro acima de 62% continua abrindo Adicionar água; a faixa ≥ 62% (inclui "Mais") é só desfazer.

## Feedback
- Adição: vibração simples (tripla se cruzou a meta, junto com a animação 07). Desfazer: sem vibração.

## Variações por aparelho
- **fr255 / fr255m**: só botões; desfazer só por BACK.
- **fr265**: botões e touch completos.
- **vívoactive 5**: Opções por swipe, toque em "Mais" ou segurar botão de baixo.
- **vívoactive 6**: sem MENU; Opções por swipe ou toque em "Mais" (dica sempre visível fora do aviso).
- 390/416: mesmas fontes; posições idênticas em %.

## Strings (pior caso 260×260)

| ID | Status | Posição | Limite |
|---|---|---|---|
| `UndoHint` | nova | y=82%, XTINY | ≤ 12 (ex. "BACK to undo" / "BACK desfaz" / "BACK deshace") |
| `HintHold` | nova (também no 02) | y=71%, TINY → XTINY; `$1$` = "1500 ml" (até 7) | ≤ 14 em TINY, ≤ 17 com fallback, já com o valor (ex. "Hold: +$1$" / "Segure: +$1$" / "Mantén: +$1$") |
| `Added500` | **removida** | — | substituída por concatenação `"+" + N + " " + unidade` |
| `GoalReached` | alterada (uso) | só na animação (07) | ver 07 |

Reutilizadas: `StreakLabel`, `StreakDaysOne/Many`, `MainOfGoal` (linha "9999% da meta" ≤ 14), `HintMore`, `UnitMl`/`UnitOz`.


## Marcador de ritmo no anel (v0.6.0)

Mostra onde o usuário deveria estar agora: `ritmo = meta × fração`, com `fração = (agora − início) / (fim − início)` da janela de lembretes em vigor (Padrão 8:00–22:00 ou Personalizado; mesma função de `Reminder` usada pelo lembrete por ritmo, 09, e pelo glance, 10).

```
            .-~~~~|~~~~-.           anel: progresso WATER até 1250 ml
        .-~              ~-.
      /                     \ ——    <- marcador: tracinho radial TEXT
     |        1250           |         em 360° × fração (aqui ≈ 15 h)
```

| Item | Valor |
|---|---|
| Forma | traço radial (`drawLine`) atravessando o anel |
| Ângulo | `90° − 360° × fração` (mesma convenção do arco: 12 h = 0, sentido horário) |
| Raio interno → externo | 0,90r → 0,99r (passa 0,02r para dentro do anel; não invade o raio de texto 0,89r) |
| Espessura | pen max(2, round(1% da largura)) → 260: 3 px; 390: 4 px; 416: 4 px |
| Cor | TEXT (branco) nos dois tipos de tela: contrasta com TRACK (atrás do ritmo) e com WATER (à frente). MIP: cor sólida das 64. AMOLED: ~0,1% da tela acesa |
| Ordem de desenho | depois do trilho e do arco |

- **Não desenhar**: fora da janela (antes do início ou depois do fim); meta batida (anel SUCCESS); durante animações (07). Independe de os lembretes estarem ligados (a janela sempre existe e é a referência do "dia ativo").
- Sem texto e sem legenda: é um detalhe de leitura rápida, como o marcador de meta do Body Battery/passos nativos. A explicação fica no sub-rótulo de "Por ritmo" (09) e na página da loja.
- **Sem timer próprio** (bateria): a posição é calculada em cada redesenho que já acontece (`onShow`, adição, fim do aviso, virada do dia). Com o app parado na tela, o marcador pode ficar alguns minutos atrás: aceito (o app fica aberto por segundos).
- Variações: nenhuma de posição; só o pen. fr255/fr255m: MIP sem alpha, traço sólido. fr265/vívoactive: `setAntiAlias` como o anel.
- Strings: nenhuma.

## Revisão de navegação v0.4.1 (vale sobre o resto deste arquivo)
- **Janela do desfazer imediato: 4 s** (era 2 s). Depois do atalho de segurar (ou do toque longo), os 4 s contam a partir do **soltar**.
- Linha 82% durante o aviso: `UndoHint` ("BACK desfaz") em aparelho sem toque; `UndoHintTouch` ("Toque p/ desfazer") em aparelho com toque (capacidade `isTouchScreen`, nunca ID). BACK desfaz nos dois. Aberto por botão da notificação: `UndoHintMenu` ("Desfazer no menu"); BACK sai do app. Largura máx. da dica durante o aviso: 58%.
- START curto: abre Adicionar quando chegam o soltar e o `onSelect`, em qualquer ordem; se só o soltar chegar, abre após 0,3 s. Sempre uma vez.
- O bloqueio de 1 s depois de pular uma animação vale **só para BACK**. Toque longo e tecla presa expiram em 3 s: BACK sempre funciona.

## v1.1.0 (vale sobre o resto deste arquivo)

### Desfazer
- O desfazer rápido (aviso de 4 s) **apaga o registro mais recente da lista Hoje** (12), pela mesma função de apagar; a pilha `K_UNDO` deixa de existir. Visual e tempos sem mudança.
- Aberto por botão de notificação (inclusive o 2º botão, "+ copo pequeno"): dica `UndoHintMenu` com o texto novo ("Apague em Hoje", 12).
- Toda adição (menu, Personalizado, atalho, notificação) grava o registro com a hora atual.

### Tamanhos novos (classe de tamanho na 00)
- **218 (fr255s/sm, pior caso, sem toque)**: posições em % sem mudança. Larguras: total (NUMBER_MEDIUM) em 80% = 174 px — 4 dígitos cabem; 5 dígitos já caem para NUMBER_MILD. Meta "/ 6000 ml" SMALL em 85% = 185 px ✓. Linha de estado "9999% da meta" TINY em 72% = 157 px: no limite → `drawFit` para XTINY. `UndoHint`/`UndoHintMenu` XTINY em 58% = 126 px ≈ 14 car. ✓ em PT/ES; DE/FR provavelmente vão a 2 palavras curtas (Localização). Sequência "999 dias" SMALL em 71% ✓.
- **Risco vertical no 218**: o total (centro 44%) e a meta (centro 60%) ficam a 16% = 35 px de distância; se NUMBER_MEDIUM do fr255s tiver mais de ~34 px de altura, encostam. Regra: se `hTotal/2 + hMeta/2 > 16% da altura`, o total desce um degrau (NUMBER_MILD). [testar]
- **240 / 280 MIP com toque (fēnix 7S/7X, Enduro)**: como o 260; zonas de toque em % sem mudança.
- **360–466 AMOLED**: coluna "grande". Anel 7% de r (454: 16 px). Marcador de ritmo: pen 5 px em 454/466. Nada mais muda.
- **E + B (Venu 4, Approach S72)**: idêntico ao vívoactive 6 (Opções por swipe para cima ou toque em "Mais"; dica "Mais" sempre visível fora do aviso).
- **Instinct AMOLED sem toque**: idêntico ao FR255 (botões); subtela não é usada.
