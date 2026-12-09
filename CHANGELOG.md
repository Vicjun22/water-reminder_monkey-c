# Histórico de versões

Todas as mudanças relevantes do **Water Reminder** são registradas aqui.
O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e as versões seguem o [Versionamento Semântico](https://semver.org/lang/pt-BR/).

## [1.0.0] - 2026-12-09

Primeira versão pública, enviada à Connect IQ Store. Mesmo código da 0.6.0.

### Adicionado
- Página da loja em inglês, português e espanhol (`docs/store/`) e política de privacidade (`PRIVACY.md`).

## [0.6.0] - 2026-12-09

### Adicionado
- Conquistas em cinco páginas, com scroll infinito: sequências (com aviso de "falta pouco para o recorde"), últimos 7 dias (barras, linha tracejada da meta, valor de hoje e valor do dia ao selecionar uma barra), últimos 30 dias (calendário de pontos), medalhas e estatísticas.
- Medalhas: 7, 30, 100 e 365 dias de sequência e 100 L bebidos. Ao ganhar uma medalha, animação com vibração (e som nos Forerunner). Medalhas de sequência já conquistadas acendem na atualização, sem animação.
- Estatísticas: média dos últimos 7 dias, total bebido (contado a partir desta versão), dias com meta batida nos últimos 30 dias e melhor dia.
- Notificação noturna: com os lembretes ligados, perto do fim do horário dos lembretes (padrão 21h às 22h), no máximo uma por dia e só se a meta ainda não foi batida. Avisa quanto falta para a meta ou para um novo recorde de sequência. Depois dela, nenhum outro lembrete no dia.
- Lembretes → **Por ritmo** (ligado por padrão): o lembrete comum só aparece se você estiver atrasado em relação ao ritmo esperado do dia.
- Marcador de ritmo no anel da tela principal e na barra do glance: onde você deveria estar agora.
- Glance com linha de estado enquanto a meta está aberta e os lembretes ligados: "No ritmo" ou o horário do próximo lembrete.
- Complicação de mostrador com o progresso do dia em %, para mostradores Connect IQ compatíveis e o Face It. Com os lembretes desligados, ela só atualiza (inclusive na virada do dia) quando o app é aberto.

### Alterado
- Nenhum lembrete, pergunta pós-treino ou notificação noturna com o relógio em "Não perturbe" ou no horário de sono.
- Histórico ampliado de 7 para 30 dias, guardando também os ml de cada dia. A atualização mantém os 7 dias já registrados.
- No AMOLED, medalhas acesas são desenhadas como anel, com menos área acesa.

### Privacidade
- O app continua sem nenhuma conexão: nada sai do relógio.
- Nova permissão `ComplicationPublisher`: o % do dia (só esse número) fica visível para os mostradores compatíveis que você escolher usar. Nenhum outro dado é compartilhado.
- `UserProfile` agora também lê o horário de sono configurado no relógio, só para silenciar os lembretes enquanto você dorme. Esse horário não é gravado nem exibido. Do histórico de atividades continuam sendo lidos só o início e a duração dos treinos.

## [0.5.0] - 2026-12-09

### Adicionado
- Ajustes → **Unidades**: Automático (segue o relógio, padrão), Métrico (ml, kg) ou Imperial (oz, lb). Vale para o app, o glance e o lembrete. Trocar a unidade só muda a exibição: nenhum valor salvo é convertido.
- Conquistas em duas páginas, com scroll infinito: sequências (número maior) e gráfico dos últimos 7 dias, com indicador de página. DOWN / deslizar para cima vai para a página 2; UP / deslizar para baixo volta; START ou toque alternam; BACK sai de qualquer página.

### Alterado
- O lado do indicador de página segue os botões de cada aparelho (esquerda nos Forerunner, direita nos vívoactive), definido por configuração de compilação.

## [0.4.2] - 2026-12-09

Primeira versão publicada no GitHub (pré-lançamento, ainda não enviada à Connect IQ Store).

### Adicionado
- Tela principal com o total bebido / meta do dia, anel de progresso, percentual real (inclusive acima de 100%) e sequência de dias.
- Menu Adicionar com a garrafa favorita, opções rápidas, quantidade personalizada e Desfazer (até 5 registros do dia).
- Atalho: segurar START por 1,5 s (ou toque longo) adiciona a garrafa favorita.
- Desfazer imediato: aviso de 4 s após cada registro.
- Meta pelo peso (35 ml por kg), manual ou inteligente (+500 ml por hora de treino, até +1.500 ml por dia).
- Animações com vibração ao bater a meta e ao alcançar a melhor sequência; sons do app nos Forerunner.
- Conquistas com sequência atual, melhor sequência e histórico de 7 dias.
- Lembretes com o app fechado (padrão das 8h às 22h a cada 1 h, ou personalizado) com botão "+ garrafa" na notificação; não lembram durante treinos, depois da meta batida nem logo após um registro.
- Pergunta pós-treino para registrar a água bebida no treino.
- Glance com o resumo do dia.
- Unidades ml/kg ou oz/lb conforme a configuração do relógio.
- Virada automática do dia, inclusive com o app aberto à meia-noite.
- Textos em inglês, português e espanhol; navegação completa por botões e por toque.
- Suporte a Forerunner 255, 255 Music, 265, vívoactive 5 e vívoactive 6.

### Segurança e privacidade
- 100% offline: nenhum dado sai do relógio.
- Permissões: Background, Notifications e UserProfile (somente início e duração dos treinos, para a meta inteligente e a pergunta pós-treino).
- Todos os dados salvos são validados e migrados entre versões sem perda.
