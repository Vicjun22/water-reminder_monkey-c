# WaterReminder — regras vigentes

App Connect IQ (Monkey C) para relógios Garmin que lembra o usuário de beber água e registra o consumo diário.
Fonte da verdade para a sessão principal e para os agentes de `.claude/agents/`. Decisão nova de produto ou técnica: registrar aqui **em uma linha, só a regra**; o contexto e o motivo vão para `docs/history.md` (histórico completo até a 1.2.0, ler só quando precisar do motivo de algo antigo).

## Princípios
- 100% offline: sem conexão com celular ou internet, sem coleta de dados, sem permissão `Communications`.
- Aparência e comportamento de app nativo Garmin. Fundo preto.
- Bateria e memória primeiro: redesenhar só quando algo muda; nenhum timer sem necessidade.
- Toque e botões completos em todos os aparelhos. Sem tela de toque (FR255 e outros): tudo pelos botões. Nunca depender só de `onMenu` (vívoactive 6 não tem MENU) nem de UP/DOWN (vívoactive/Venu não têm).

## Aparelhos e idiomas
- **65 ids** no `manifest.xml` (lotes 1–3 de `docs/devices-expansion.md`), `minApiLevel` 5.1.0, SDK 9.3.0. Representantes de teste: fr255 (260 px MIP, sem toque, 512 KB, pior caso de texto), fr255s, fr265, fenix847mm, venu445mm, vivoactive6. Fora: Venu X1, Instinct mono, Instinct Crossover (AMOLED excluído: ponteiros cobrem a tela).
- Ícones: `resources/` (40 px) e `resources-iconNN/` via `resourcePath` no `monkey.jungle`.
- Capacidades por build em `monkey.jungle` → `Caps.mc` (nunca por id no código): `SOUNDS` (todos menos vívoactive 5/6), `CUSTOM_TONES` (25 ids com beeper que tocam `ToneProfile`), `SOUND_DEFAULT_ON` (só Forerunner), `DOTS_LEFT` (quem tem UP/DOWN). Aparelho novo começa com padrões seguros (sem som).
- Idiomas: `eng` (padrão), `por`, `spa`, `deu`, `fre`, `ita`; mesmas chaves em todos (CI confere). Segue o idioma do relógio; nenhum texto fixo no código.

## Layout (tela redonda)
- Tudo relativo a `dc.getWidth()/getHeight()`. Texto longo só na faixa central; validar no idioma mais longo em 260×260.
- Limites (260 px): título de menu ≤ 12 caracteres, item ≤ 14, Confirmation ≤ 32. Altura de fonte pela tinta do glifo (`Ui.ink`).
- Paleta que funcione nas 64 cores do MIP (sem alpha); AMOLED com pouca área acesa (`requiresBurnInProtection`).
- Nunca `Menu2.setFocus(0)` (rola o menu no va6/Venu 4): usar `MenuUtil.focus`.
- Specs de tela em `docs/screens/`; strings em `docs/strings.md`.

## Plataforma
- Lembretes = background service com evento temporal (`Duration` = intervalo, mínimo 5 min) e `Notifications.showNotification`. Background mínimo, código `(:background)`, lê só o necessário e grava só chaves próprias (nunca o total do dia). `Attention` proibido no background: o som/vibração do lembrete segue os alertas do relógio.
- Botão da notificação abre o app (`:launchedFromNotification`); ação idempotente (dia + hora em `:data`). Não existe "Adiar" (background não recebe a ação).
- Glance `(:glance)` lê o Storage só pelas funções de `Reminder`; não pinta fundo; título nunca corta letras (`AppName` → `FONT_XTINY` → `AppNameShort` → sem título).
- Todo código `(:background)` também entra na memória do glance (mesmo sem uso): manter o background enxuto.
- Complicação publicada pelo módulo `Publish` (app em adicionar/desfazer/virar o dia; background só na virada).
- `UserProfile.getProfile()` só para `sleepTime`/`wakeTime`; histórico de atividades nunca guardado inteiro (laços ≤ 30 itens).
- Atualização do app é feita pelo Garmin Connect/Connect IQ Store no celular; o app não consegue verificar nem instalar versões (não há API).

## Regras de produto vigentes
- Navegação: principal → START/toque no centro = menu Adicionar (garrafa favorita em foco; quantidades rápidas de `K_QUICK`; Personalizado; lista **Hoje** por último). Segurar START 1,5 s ou toque longo = +garrafa. DOWN/swipe para cima/MENU/toque em "Mais" = Opções (Meta, Conquistas, Ajustes). BACK sai. Detalhes na spec 01.
- Sem teto na meta (anel cheio, texto com o valor real e "140% da meta"); `TOTAL_MAX` só como sanidade. "Meta atingida" comemora uma vez por dia.
- Meta por peso 35 ml/kg (arredonda 50 ml, máx. 6000); manual 1000–6000 passo 100; unidades Automático/Métrico/Imperial (`Reminder.imperial()` é o único ponto de decisão); guarda sempre ml e décimos de kg.
- Desfazer = apagar o registro mais recente da lista Hoje (`K_LOG`, até 30); aviso de 4 s após adicionar (BACK ou toque desfaz; não após ação de notificação).
- **Ordem de decisão do lembrete** (`shouldRemind`): 1) desligados → nada; 1b) dia inativo ou pausado hoje → nada, sem gravar; 2) fora da janela ou meta batida → nada; 3) DND/sono → nada, sem gravar; 4) em treino → nada, sem gravar; 5) noturna (janela [F − max(60, I), F], uma por dia, ignora ritmo e "registrou há pouco"; depois dela nenhum outro lembrete no dia); 6) ritmo ligado e não atrasado → nada; 7) registrou há < I → nada; 8) lembrou há < I → nada; 9) lembrete comum. Pós-treino (≥ 10 min, terminado há < 2 h) ignora janela, meta e dias ativos; respeita desligado, pausa, DND e sono.
- Padrões: lembretes ligados 8h–22h a cada 1 h, ritmo ligado, meta inteligente desligada (+500 ml/h de treino, teto +1500), vibração ligada.
- Conquistas: 5 páginas em scroll infinito (Sequências, 7 dias, 30 dias, Medalhas, Estatísticas). Medalhas 7/30/100/365 dias e 100 L.
- Sons (Ajustes → Sons): por evento (meta, recorde, medalha): Sem som, Clássico, Alerta, Pássaro (+ Fanfarra, Gota, Vitória, Sino com `CUSTOM_TONES`). Em builds `CUSTOM_TONES`, todos (inclusive Clássico) tocam como `ToneProfile` (notas 1500–4200 Hz), porque `TONE_SUCCESS` e `TONE_CANARY` são mudos no FR265 (1.3.1, confirmado pelo usuário). Prévia toca sempre; eventos respeitam tons do relógio e DND.

## Dados (regra permanente)
- Atualizar nunca apaga dados do usuário. `Store` tem versão de esquema (**v7**); mudança de formato = migração idempotente + teste; chave nova com padrão seguro; chave antiga só sai depois de migrada; dado inválido volta ao padrão daquele campo sem apagar os outros.
- Chaves em uso até 47 (38 reservada); **próxima livre: 48**.

## Extensibilidade (regra permanente)
Novo aparelho: id no manifest + `resourcePath`/`excludeAnnotations` no jungle. Novo idioma: código em `<iq:languages>` + `resources-<lang>/strings/strings.xml`. Passo a passo em `docs/extending.md`.

## Build e testes
- SDK: `%APPDATA%/Garmin/ConnectIQ/Sdks/connectiq-sdk-win-9.3.0-*/bin`; chave `c:/Garmin/connectiq-sdk-manager-windows/developer_key` (nunca commitar).
- Build: `monkeyc -d <id> -f monkey.jungle -o bin/<id>.prg -y <chave> -l 3 -w -r`; pacote `-e`. Testes: `-t`, depois `monkeydo bin/test.prg <id> /t` (no Git Bash, `MSYS_NO_PATHCONV=1`). Exigência: sem avisos, todos os testes passando.

## Publicação
- Loja: https://apps.garmin.com/apps/13c511b6-91db-4944-96fe-d0f0e259b564 — o usuário envia o pacote (`dist/*.iq`, fora do git) com os textos de `docs/store/listing.md`. Versão em `VERSION` (`SettingsMenu.mc`).
- GitHub https://github.com/Vicjun22/water-reminder_monkey-c (`gh` em `C:\Program Files\GitHub CLI\gh.exe`): branch → PR → check `strings` → merge normal (sem `--admin`) → tag sem "v" + Release. Licença todos os direitos reservados. Capturas `docs/tests/*-shots/` fora do git.

## Pendências e decisões abertas
- **1.3.1** (2026-12-13): Clássico como `ToneProfile` nos builds `CUSTOM_TONES` (usuário confirmou no FR265: Clássico mudo, os outros sons tocam). 78 builds, 45 testes.
- **Último publicado:** 1.3.0 (GitHub, PR #7, squash `e9bcef7`, tag e Release `1.3.0`); enviada à loja pelo usuário em 2026-12-13 (aguardando aprovação da Garmin). Teste no relógio real ainda pendente para: ordem real do START, segurar UP no FR, histórico de atividades, "tela preta" no FR265 (não reproduzida, `docs/tests/v1.2.0-tela-preta.md`), "Symbol Not Found".
- **1.3.0 (decisão do usuário, 2026-12-13):** ajuste em Notificações "só com o relógio no pulso" (sem batimento recente → não lembra), **desligado por padrão**; sem permissão nova (`currentHeartRate` + `ActivityMonitor.getHeartRateHistory`, carregando = fora; falha aberta; passo 3 da ordem; pós-treino ignora). Parecer em `docs/offwrist-1.3.0.md`. Status: implementada e verificada (tester, segurança, performance, revisor, beta: docs/tests/v1.3.0.md, docs/audits/*-v1.3.0.md, docs/reviews/*1.3.0.md). Sem nenhuma amostra de FC = no pulso; aviso só com amostra velha/255 há 2 h. 78 builds sem avisos; 45 testes; app 67,0 / bg 8,4 / glance 12,2 KB. Loja: seção 1.3.0 em `docs/store/listing.md`. Inclui a correção de sons da 1.2.1.
- Decisão do usuário pendente: pedido de avaliação no relógio (`startUserReview` fala com a loja). Planejado para 1.3: "Por que não lembrou?" (A1) e convite de avaliação com QR na tela Versão (A2).

## Equipe e fluxo
Comandante (sessão principal) distribui, junta e conversa com o usuário; subagentes não chamam subagentes. Agentes: `connectiq-specialist`, `screen-designer`, `illustrator`, `programmer`, `localization`, `tester`, `performance-auditor`, `security-jarvis`, `beta-user` (Sonnet), `market-analyst` (Sonnet), `code-reviewer`.
Fluxo: especialista → designer + localização → ilustrador → programador → tester, performance, segurança, revisor → beta.
Economia de tokens: ver `docs/token-economy.md` (regras para comandante e agentes).

## Textos
- Nome "Water Reminder" em todos os idiomas. Sem separador de milhar. "Ajustes" (PT/ES), "Beber água" (PT).
