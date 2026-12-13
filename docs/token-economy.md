# Economia de tokens (Claude Code) — análise e regras

Data: 2026-12-13. Pedido do usuário: gastar menos do limite de 5 h e do semanal sem perder qualidade (regra do usuário: não cortar agentes nem verificações).

## O que as soluções do mercado fazem
| Solução | O que é | Uso aqui |
|---|---|---|
| CLAUDE.md curto (< ~200 linhas) | É reenviado a cada mensagem e a cada agente | **Aplicado**: 51 KB → 8 KB (−84%); histórico em `docs/history.md` |
| Cache de prompt | Automático no Claude Code; quebra se o início do contexto muda (modelo, esforço, CLAUDE.md no meio da sessão) | Escolher modelo/esforço no início; não trocar no meio |
| `/clear` entre tarefas, `/compact` em sessões longas | Evita reenviar conversa velha | Hábito do usuário/comandante |
| `/context` e `/usage` | Mostram o que ocupa contexto e o uso do plano | Conferir quando a sessão ficar pesada |
| Modelo por agente | Sonnet/Haiku para tarefas mecânicas | Já: beta-user e market-analyst em Sonnet |
| `ccusage` (npm, comunidade) | Relatório de uso por bloco de 5 h a partir dos logs locais | Opcional: `npx ccusage blocks --live` (roda só local) |
| Negar leitura de pastas pesadas | Evita ler binários/capturas por engano | **Aplicado** em `.claude/settings.json` (só capturas e `debug.log`; `bin/` e `dist/` ficam livres porque o build precisa delas) |
| `@imports` no CLAUDE.md | Não economiza (tudo carrega no início) | Não usar para isso |

## Regras para o comandante
1. Uma tarefa grande por sessão; `/clear` ao trocar de assunto (o CLAUDE.md e as memórias guardam o estado).
2. Agente só com prompt fechado: arquivos exatos, pergunta exata, formato da resposta. Nunca "leia o projeto".
3. Resposta do agente curta (≤ 40 linhas); o detalhe fica no relatório em `docs/`.
4. Trabalho pequeno e mecânico (uma correção, compilar, rodar testes) o comandante faz direto, sem agente.
5. Verificações completas (tester, performance, segurança, revisor, beta) continuam em toda versão, como pede o usuário; em paralelo, cada uma com escopo no diff da versão.
6. Ao registrar decisão no CLAUDE.md: uma linha com a regra. Motivo e contexto vão para `docs/history.md`.

## Regras para os agentes (repetidas em cada `.claude/agents/*.md`)
- Ler só os arquivos citados no pedido; buscar com Grep antes de abrir arquivo inteiro; ler trechos (offset/limit) em arquivos grandes.
- Não abrir `bin/`, `dist/`, capturas `*-shots/`, `debug.log`, nem `docs/history.md` sem necessidade.
- Resposta final ≤ 40 linhas, com o caminho do relatório; não repetir o relatório na resposta.
