# 12 — Lista "Hoje" (Menu2 nativo + Confirmation) — v1.1.0

## Objetivo
Ver cada registro de água de hoje com a hora e apagar qualquer um deles, não só o último. Substitui o item "Desfazer" e a pilha de 5 registros (`K_UNDO`) do menu Adicionar (02).

## Dados (parecer do especialista, resumo)
- `K_LOG` = 41: até 30 registros de hoje, cada um `minuto × 65536 + ml` (minuto 0–1439; **1440 = hora desconhecida**, vindo da migração de `K_UNDO`).
- `K_TOTAL` continua a fonte da verdade. `antes = K_TOTAL − soma(K_LOG)`; se `antes > 0`, aparece a linha **Antes** (não apagável).
- 31º registro do dia: o mais antigo sai da lista e passa a fazer parte de "Antes" (o total não muda).
- Apagar: grava lista → total, `uncountToday`, `publish` (complicação), `K_LAST_LOG` = registro restante mais novo (sem registro com hora: o valor anterior fica). Medalhas acesas nunca apagam; a animação de meta não repete no dia (07).
- Adição parcial no `TOTAL_MAX`: o registro guarda o que entrou de fato.
- "Zerar hoje" (06) e a virada do dia esvaziam a lista (e "Antes" some).

## Onde fica
**Um lugar só: último item do menu Adicionar (02), no lugar de "Desfazer".**
- É onde o usuário já ia para corrigir um registro; fica longe do foco inicial (garrafa favorita), sem risco de toque acidental.
- Não entra em Opções: Opções é para meta, conquistas e ajustes; duplicar o item gasta memória e cria dois caminhos para a mesma coisa. Quem abre Opções procurando o dia vê o valor de hoje nas Conquistas (08, página 2).

Item no menu Adicionar:

| Rótulo | Sub-rótulo | Visível |
|---|---|---|
| `AchToday` ("Hoje") | registro mais recente: `"+" + N + " " + unidade + " " + hora` → "+250 ml 14:05" (13), "+750 ml 10:30 PM" (16); só "Antes": `LogBefore`; vazio: `LogEmpty` | **sempre** (posição fixa; o item não aparece e some) |

## Esboço (Menu2)

```
   .-~~~  Hoje  ~~~-.          título: AchToday
  |> 250 ml          |         registro mais recente, foco inicial
  |  14:05           |           sub-rótulo = hora
  |  500 ml          |
  |  11:40           |
  |  200 ml          |
  |  --:--           |         hora desconhecida (migrado da v1.0)
  |  750 ml          |         linha "Antes" (não apagável), sempre a última
  |  Antes           |           sub-rótulo LogBefore
   '-.____________.-'
```

## Formato de cada linha

| Parte | Conteúdo |
|---|---|
| Rótulo | volume na unidade efetiva (11-units), **sem** "+": "250 ml" / "8 oz". Volume é o que o usuário procura para achar o registro errado; vai na fonte maior |
| Sub-rótulo | hora no formato do relógio: 24 h "14:05"; 12 h "2:05 PM" (`TimeAm`/`TimePm`, igual à 09). Minuto 1440 → "--:--" (ASCII, sem string) |
| id do item | o próprio valor codificado (`minuto × 65536 + ml`). Dois registros iguais na mesma hora são intercambiáveis: apagar remove a primeira ocorrência a partir do mais novo |

- Ordem: **mais recente no topo**, foco inicial nele (o caso comum é corrigir o que acabou de entrar). "Antes" sempre por último.
- oz: `round(ml / 29,5735)`. Dois registros diferentes podem mostrar o mesmo oz (ex. 240 e 250 ml → 8 oz): aceito, a hora diferencia.
- Linha **Antes**: rótulo = `antes` na unidade efetiva; sub-rótulo `LogBefore`. Selecionar não faz nada (sem Confirmation, sem vibração). Para zerar tudo existe Ajustes → Zerar hoje.

## Apagar um registro
1. Selecionar a linha → `Confirmation` `ConfirmLogDelete` com `$1$` = volume ("250 ml") e `$2$` = hora ("14:05" / "--:--").
2. Sim: apaga (regras de "Dados"), **reconstrói a lista no lugar** (`deleteItem` + sub-rótulos) e o foco vai para a linha que ocupou a posição (o registro mais antigo seguinte); se era a última apagável, para a anterior. Sem vibração (igual ao desfazer).
3. Não / BACK: volta à lista, nada muda.
- A lista fica aberta depois de apagar: o usuário pode corrigir vários registros seguidos. A principal mostra o total novo ao voltar (`onShow`), sem aviso "-N ml" (o aviso é só do desfazer rápido).
- Por que pedir confirmação: é dado do dia e não há "refazer". Garmin confirma exclusões (atividades, treinos). O desfazer rápido (4 s) continua sem confirmação.
- Proteção de virada de dia: se ao confirmar o dia do Storage não for hoje, ou o registro não existir mais (ex. desfeito na principal), nada é apagado; a lista fecha (`popView`) e a principal mostra o dia novo.

## Estado vazio
- Sem registros e sem "Antes": a lista mostra **um item só**, `LogEmpty` ("Sem registros"), sem sub-rótulo. Selecionar fecha a lista (`popView`), como um "OK".
- Também acontece ao apagar o último registro com a lista aberta (sem "Antes").
- Com só "Antes": a lista mostra só a linha "Antes" (não precisa de `LogEmpty`).

## Desfazer rápido (aviso de 4 s na principal, 01)
- Passa a **apagar o registro mais recente de `K_LOG`** (o que acabou de entrar), pela mesma função do "apagar" desta tela. Sem confirmação.
- Mostra "-N ml" por 1 s como hoje. Regras de tempo, BACK, toque e notificação da 01 (v0.4.1) sem mudança.
- Aberto por botão de notificação (sem desfazer por BACK): a dica da linha 82% passa a apontar para esta lista (`UndoHintMenu`, texto alterado; ver Strings).

## Navegação

Tudo é Menu2 e Confirmation nativos; o sistema cuida da rolagem e do toque.

| Ação | 5 teclas (FR255/255s/265, fēnix, epix, Instinct AMOLED…) | E + B (vívoactive 6, Venu 4, Approach S72) / E + M + B (vívoactive 5, Venu 3) | Touch |
|---|---|---|---|
| Abrir a lista | Adicionar (START na principal) → DOWN até "Hoje" → START | botão de cima na principal → swipe até "Hoje" → botão de cima | toque no centro → swipe → toque em "Hoje" |
| Mover entre registros | UP / DOWN | — (sem teclas de rolagem) | swipe cima / baixo |
| Escolher registro (abre a confirmação) | START | botão de cima | toque na linha |
| Confirmation: Sim / Não | UP/DOWN + START (padrão do sistema) | do sistema (toque ou botão de cima confirma a opção em foco) | toque em ✓ / ✗ |
| Voltar ao menu Adicionar | BACK | botão de baixo | swipe para a direita |

- Aparelhos sem toque (FR255/255s e Instinct AMOLED) fazem tudo por botões; aparelhos só com E/B fazem a rolagem por swipe e escolhem por toque ou botão de cima. Nenhuma ação depende de MENU.
- Toque longo numa linha: nada (sem ação escondida).

## Variações por aparelho
- Menu2 nativo: fonte e altura de linha são do sistema em cada tamanho (218 a 466). Nenhuma posição própria.
- 218 (fr255s/sm): pior caso de largura; rótulo "1500 ml" (7) e sub-rótulo "10:30 PM" (8) cabem com folga.
- Memória: 31 itens no Menu2 só enquanto a lista está aberta; montar os textos ao abrir, não por item desenhado. Medir "Peak" no fr255s (512 KB).

## Strings (pior caso 218×218; limites de Menu2 da 00 com margem para DE/FR/IT)

| ID | Status | Posição | Limite | Sugestão EN / PT / ES |
|---|---|---|---|---|
| `AchToday` | reutilizada | item do menu Adicionar e título da lista | ≤ 10 | "Today" / "Hoje" / "Hoy" |
| `LogBefore` | **nova** | sub-rótulo da linha "Antes" e do item "Hoje" quando só há "Antes" | ≤ 15 | "Earlier" / "Antes" / "Antes" |
| `LogEmpty` | **nova** | item único da lista vazia; sub-rótulo do item "Hoje" vazio | ≤ 14 | "No entries" / "Sem registros" / "Sin registros" |
| `ConfirmLogDelete` | **nova** | Confirmation; `$1$` = volume, `$2$` = hora | ≤ 32 com "1500 ml" e "10:30 PM" | "Delete $1$ ($2$)?" / "Apagar $1$ ($2$)?" / "¿Borrar $1$ ($2$)?" |
| `UndoHintMenu` | **alterada (texto)** | principal y=82%, XTINY, larg. 58% | ≤ 14 | "Edit in Today" / "Apague em Hoje" / "Bórralo en Hoy" (era "Desfazer no menu") |
| `AddUndo` | **remover** | — | — | item "Desfazer" substituído por "Hoje" |
