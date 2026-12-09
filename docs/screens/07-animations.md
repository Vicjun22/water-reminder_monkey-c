# 07 — Animações: meta do dia, nova melhor sequência e marco desbloqueado (v0.6.0)

## Objetivo
Comemorar meta, recorde e marcos (medalhas da 08) em ≤ ~3 s cada, sem bitmaps e sem timer depois que terminam.

## Onde e quando

- Desenhadas **pela própria MainView** (um modo `_anim`), não em View nova: sem push/pop, sem memória extra de View.
- Gatilhos (decididos na adição, consumidos pela principal):
  - **Meta**: o total cruzou a meta nesta adição **e** ainda não houve animação de meta hoje (salvar a data da última; "Zerar hoje", Desfazer e cruzar de novo não repetem).
  - **Sem teto**: depois da meta, as adições continuam somando normalmente e mostram só o aviso de desfazer (01), sem animação nem vibração tripla. Nunca há bloqueio nem aviso "Meta atingida!" fora da animação.
  - Meta inteligente (Etapa 4) aumenta a meta depois de batida: o anel volta a ter progresso; cruzar a meta nova no mesmo dia **não** anima de novo (uma comemoração por dia).
  - **Melhor sequência**: a sequência atual passou a ser **maior** que a melhor anterior **e** a nova melhor ≥ 2 (evita "recorde" no primeiro dia de uso).
- Adição pelo menu ou Personalizado: o delegate grava `Feedback.pendingAnim` (bits META=1, RECORDE=2); `MainView.onShow` inicia. Atalho (garrafa favorita) e ação de notificação: inicia direto na MainView.
- Durante a animação o aviso "+N ml" não aparece (a linha 2 mostra o total do dia). **Ao terminar (ou ao ser pulada), a principal mostra o aviso de desfazer de 2 s** (01), para a adição que cruzou a meta também poder ser desfeita na hora. O timer do aviso e o da meia-noite são rearmados depois.
- Ordem quando as duas ocorrem: **meta → recorde**, uma depois da outra, nunca sobrepostas.

## Tempo (um único Timer, o já existente da MainView)

| Caso | Fase animada | Fase parada | Total |
|---|---|---|---|
| Só uma animação | 5 quadros × 200 ms = 1 s | 2 s | 3 s |
| Duas em sequência | meta 1 s + 1 s; recorde 1 s + 1,5 s | — | 4,5 s |

Fase animada: timer repetitivo de 200 ms. Fase parada: um timer único (nenhum redesenho). No fim: timer parado, volta ao desenho normal da principal (1 redesenho). `onHide` cancela tudo; animação pendente não é reapresentada.

## Layout comum

```
            .-~~~~~~~~~~-.          anel na borda (como 01)
        .-~       /\       ~-.      ícone: y 20%–56%
      /          /  \         \
     |          (    )         |
     |           '--'          |
      \     Meta batida!      /     y=66%  linha 1  SMALL
        '-.  2500 ml hoje  .-'      y=77%  linha 2  TINY (fallback XTINY)  TEXT_2
            '-.        .-'
```

Raio útil de texto 0,89r (anel desenhado). Fontes iguais nos três tamanhos; fallback do 00-design-system.

## A) Meta do dia atingida

Gota: círculo de raio `R = 12% de min(w,h)` com centro (50%, 44%); ponta em (50%, 44% − 2R) ligada aos pontos tangentes `(cx ± 0,866R, cy − 0,5R)`. Desenho = `fillCircle` + `fillPolygon` (3 pontos).

| Quadro | Gota | Anel |
|---|---|---|
| 1 | contorno WATER (pen 2% da largura): `drawArc` inferior + 2 linhas; enchimento 20% | arco WATER da posição atual até +20% do que falta |
| 2–5 | enchimento 40/60/80/100% (`setClip` de y nível até a base, depois `fillCircle`+`fillPolygon` em WATER, `clearClip`) | +40/60/80/100% do que falta |
| 5 e parada | gota cheia + check TEXT no centro do círculo (mesmo traço do check da 04, largura 10%) | círculo inteiro SUCCESS |

Textos: linha 1 `GoalReached` em SUCCESS (frase única de "meta atingida" no app); linha 2 `AnimGoalToday` (`$1$` = total de hoje + " " + unidade) em TEXT_2. Desenhados a partir do quadro 1 (sem piscar).

Vibração (se Vibração ligada): o padrão triplo atual da meta, no quadro 1 (substitui o da adição).

## B) Nova melhor sequência

Chama: polígono em STREAK com base em (50%, 56%) e altura `H = 32%` da tela × escala. Pontos (x, y para cima) em frações de H:
`(0,1) (0.18,0.62) (0.32,0.38) (0.35,0.18) (0.25,0.04) (0,0) (−0.25,0.04) (−0.35,0.18) (−0.32,0.38) (−0.12,0.55) (−0.08,0.75)`.
Miolo: mesmo polígono × 0,45, base 3% de H acima, em TEXT.
Raios: 8 traços STREAK (pen 1,5% da largura), radiais, de 0,22 a 0,27 da largura a partir do centro da chama (50%, 40%); conjunto A = 0°/90°/180°/270°, B = 45°/135°/225°/315°.
**v0.6.0 (bug B1 do tester):** nenhum raio pode tocar a linha 1. Cada raio termina no máximo 2% da altura acima do topo do texto da linha 1 (centro 66% − meia altura de SMALL); o raio que ficaria com menos de 2% da largura não é desenhado. Na prática, o raio de 270° (para baixo) some nas três telas e os de 225°/315° ficam como estão ou levemente encurtados.

| Quadro | Chama | Raios |
|---|---|---|
| 1 / 2 / 3 | escala 0,4 / 0,7 / 1,0 | — |
| 4 | 1,0 | A |
| 5 | 1,0 | B |
| parada | 1,0 | A + B |

Anel: círculo inteiro SUCCESS, estático (recorde só acontece com meta atingida). Linha 1 `AnimBestTitle` em STREAK; linha 2 `StreakDaysOne/Many` com o novo recorde, em TEXT_2.

Vibração (se ligada): 2 pulsos longos (100/500 ms, pausa 200 ms) no quadro 1 — diferente do triplo da meta.

## C) Marco desbloqueado (v0.6.0)

Reaproveita o esqueleto da B (mesmos quadros, raios, tempos e vibração); só o ícone e os textos mudam.

```
            .-~~~~~~~~~~-.          anel: estado real da principal
        .-~   \   |   /    ~-.      raios A/B (como na B) em volta de (50%, 40%)
      /    -   ( 30 )   -     \     medalha: centro (50%, 40%), raio 16% de min(w,h)
     |        /   |   \        |
      \     Novo marco!       /     y=66%  AnimMedalTitle  SMALL  STREAK / WATER
        '-.    30 dias     .-'      y=77%  rótulo          TINY → XTINY  TEXT_2
            '-.        .-'
```

- Medalha acesa igual à da página Marcos (08), em escala (AMOLED: anel grosso de 0,2·R, número/gota na cor da medalha, v0.6.0): disco STREAK (sequência) ou WATER (volume), anel interno BG em 0,8·R, número em BG em NUMBER_MILD (260) / NUMBER_MEDIUM (390/416), descendo pela largura (máx. 1,4·R); volume: gota TEXT no centro. Raio final `R = 16% de min(w,h)`; os raios da B começam em 22% da largura, fora da medalha.

| Quadro | Medalha | Raios |
|---|---|---|
| 1 / 2 / 3 | escala 0,4 / 0,7 / 1,0 (número só no quadro 3) | — |
| 4 | 1,0 | A |
| 5 | 1,0 | B |
| parada | 1,0 | A + B |

- Raios na cor da medalha (STREAK ou WATER). Anel da borda: estado real da principal (SUCCESS se a meta está batida; o marco de 100 L pode sair sem meta batida, aí o anel mostra o progresso normal, estático).
- Linha 1: `AnimMedalTitle` na cor da medalha. Linha 2: sequência → `StreakDaysMany` ("30 dias"); volume → "100 L" / "3381 oz" (número + " " + `UnitL`/`UnitOz`, como o rótulo da 08).
- Vibração (se ligada): a da B (2 pulsos longos). Som (só Forerunner, ajuste Sons ligado): o tom do recorde.
- Gatilho: na adição, depois de recalcular a sequência e o acumulado, comparar com o bitmask de marcos. Bit novo → gravar o bit **antes** de animar (fechar o app no meio não repete) e enfileirar. Migração acende marcos sem animação (parecer). Desfazer não apaga o marco nem reanima depois.
- `Feedback.pendingAnim` ganha os bits MARCO_SEQ = 4 e MARCO_VOL = 8 (com META = 1, RECORDE = 2).

### Ordem quando coincide (vale sobre "Ordem quando as duas ocorrem")
1. **Meta** (A).
2. **Marco de sequência** (C) **ou** recorde (B) — nunca os dois. Um marco de sequência é sempre também um recorde na primeira vez (a sequência chega a 7/30/100/365 pela primeira vez, logo passou a melhor), então a C **substitui** a B: mostrar as duas seria repetir "você bateu o recorde" duas vezes. Se mais de um marco de sequência acender de uma vez (só por correção de dados), mostrar só o maior.
3. **Marco de volume** (C, 100 L), pode vir sozinho (sem meta) ou depois dos anteriores.

| Caso | Sequência | Tempo |
|---|---|---|
| Só marco | C: 1 s + 2 s | 3 s |
| Meta + marco de sequência | A 1 s + 1 s; C 1 s + 2 s | 5 s |
| Meta + recorde + 100 L | A 1 + 1; B 1 + 1,5; C 1 + 2 | 7,5 s |
| Meta + marco de sequência + 100 L | A 1 + 1; C 1 + 1,5; C 1 + 2 | 7,5 s |

Regra geral: cada animação que não é a última tem pausa de 1 s (meta) ou 1,5 s (demais); a última, 2 s. Cada fase vibra no seu quadro 1 (o padrão da fase). Qualquer tecla/toque pula **toda** a fila (sem mudança). O aviso de desfazer vem depois da última.

## Pular

| Entrada | Efeito |
|---|---|
| Qualquer tecla ao pressionar (START, BACK, UP, DOWN, MENU; botões do vívoactive) | encerra **todas** as animações da fila e volta à principal. A tecla é consumida: BACK não sai do app, START não abre o menu, DOWN não abre Opções |
| Toque, toque longo, swipe | idem, consumidos |
| Soltar START do atalho de 1,5 s (e o `onSelect` que chega ao soltar) | **ignorado**, não pula |

A tecla que pula é consumida e abre a janela de 1 s (`SWALLOW_MS`): um BACK logo depois não desfaz a adição no aviso que vem em seguida.

## Paleta
WATER, SUCCESS, STREAK, TEXT, TEXT_2 — todas do 00-design-system (64 cores MIP). Sem cor nova, sem alpha. Áreas brancas só no miolo/check (pequenas, ok no AMOLED).

## Variações por aparelho
Nenhuma de layout (tudo em %). fr255/fr255m: pular só por botão. vívoactive 6: pular por toque ou pelos 2 botões.

## Strings (pior caso 260×260)

| ID | Status | Posição | Limite |
|---|---|---|---|
| `GoalReached` | alterada (uso e texto) | y=66%, SMALL; único lugar onde aparece | ≤ 14; uma frase por idioma ("Goal reached!" / "Meta batida!" / "¡Meta lograda!") |
| `AnimGoalTitle` | **removida** | — | unificada em `GoalReached` |
| `AnimGoalToday` | alterada | y=77%, TINY; `$1$` = número + unidade (até "99999 ml") | ≤ 14 com o valor ("$1$ today" / "$1$ hoje" / "$1$ hoy"); fallback XTINY |
| `AnimBestTitle` | sem mudança | y=66%, SMALL | ≤ 14 |

Reutilizadas: `StreakDaysOne`, `StreakDaysMany` (linha 2 do recorde, ≤ 12).

### v0.6.0 (marco desbloqueado)

| ID | Status | Posição | Limite | Escopo | Sugestão EN / PT / ES |
|---|---|---|---|---|---|
| `AnimMedalTitle` | **nova** | C, y=66%, SMALL | ≤ 14 | app | "New milestone!" / "Novo marco!" / "¡Nuevo hito!" |

Reutilizadas na C: `StreakDaysMany` (linha 2, ≤ 12), `UnitL`, `UnitOz`.
