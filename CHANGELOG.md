# Histórico de versões

Todas as mudanças relevantes do **Water Reminder** são registradas aqui.
O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e as versões seguem o [Versionamento Semântico](https://semver.org/lang/pt-BR/).

## [1.3.1] - 2026-12-13

### Corrigido
- Som **Clássico** mudo no Forerunner 265 (confirmado no relógio real): nos relógios com melodias próprias, agora toca como melodia, igual aos outros sons. Sem mudança nos dados.

## [1.3.0] - 2026-12-13

### Adicionado
- Lembretes → **Só no pulso** (desligado por padrão): com o ajuste ligado, não há lembrete nem notificação noturna quando o relógio está fora do pulso (sem frequência cardíaca recente) ou carregando. A pergunta pós-treino não é afetada. O app lê a FC do próprio relógio só na hora do lembrete, sem gravar nem enviar, e sem permissão nova.
- Aviso "Sem FC: sem avisos" no item quando o relógio não mede FC no pulso há 2 h (ex.: FC no pulso desligada nas configurações).

### Corrigido
- Sons **Pássaro** e **Alerta** mudos no Forerunner 265: nos relógios com melodias próprias, agora tocam como melodia. Gota e Sino usam notas mais graves, na faixa que o beeper reproduz bem.

### Dados
- Atualizar não apaga nada. Chave nova `K_WRIST` (47); ausente = desligado. Esquema continua v7.

## [1.2.0] - 2026-12-10

### Adicionado
- Ajustes → **Sons**: escolha o som de cada comemoração (meta atingida, novo recorde, nova medalha), com prévia ao selecionar e opção "Sem som". Sons do sistema (Clássico, Alerta, Pássaro) em todos os relógios com som; melodias próprias (Fanfarra, Gota, Vitória, Sino) nos relógios com beeper confirmado.
- Aviso no fim da tela Sons quando os tons do relógio estão desligados.

### Alterado
- Sons de conquista em todos os relógios, menos vívoactive 5 e 6 (antes só nos Forerunner). Nos relógios que não tinham som (fēnix, epix, MARQ, D2, Descent, Enduro, Instinct, Venu, Approach) as três comemorações começam em "Sem som"; ligue em Ajustes → Sons. Os Forerunner continuam com som. Os sons respeitam os tons do relógio desligados e o Não perturbe; a vibração segue o ajuste Vibração.
- O interruptor "Sons do app" deu lugar ao submenu Sons.

### Dados
- Atualizar não apaga nada. Quem tinha "Sons do app" desligado fica com "Sem som" nas três comemorações. Um valor de som inválido no armazenamento volta ao padrão do relógio ("Sem som" fora dos Forerunner).

## [1.1.0] - 2026-12-10

### Adicionado
- 65 relógios (Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive e Approach), com `minApiLevel` 5.1.0.
- Alemão, francês e italiano, além de inglês, português e espanhol.
- Lista **Hoje** (último item do menu Adicionar): cada registro do dia com a hora; qualquer um pode ser apagado (com confirmação). O título mostra o total do dia quando cabe ("Hoje · 1250 ml"). O que não está na lista (registros além de 30 ou sem hora conhecida) aparece como "Sem horário".
- Ajustes → **Quantidades**: escolha até 6 quantidades do menu Adicionar (alterar, "Nova quantidade", remover, usar padrão). Quantidades repetidas não são aceitas (também em oz).
- Lembretes → **Pausar hoje** (também em Opções; só aparece com os lembretes ligados) e **Dias ativos** (lista com caixas de seleção; pelo menos 1 dia). Em dia pausado ou inativo não há lembrete nem notificação noturna. A pergunta pós-treino respeita a pausa, mas não os dias ativos (treino pode acontecer em qualquer dia).
- Segundo botão nas notificações: "+ copo pequeno" (a menor quantidade diferente da garrafa favorita).
- Glance: "Pausado hoje" e o próximo lembrete com o dia quando não é hoje ("Próximo: seg 8:00").

### Alterado
- O item "Desfazer" do menu Adicionar deu lugar à lista Hoje; o desfazer rápido (aviso de 4 s) apaga o registro mais recente da lista.
- Quantidades padrão do menu Adicionar: 200, 250, 300, 500, 750 e 1000 ml (8, 12, 16, 20, 24 e 32 oz). 100 e 150 ml saíram do padrão; podem ser adicionadas em Ajustes → Quantidades.
- Glance: título, linha de estado e símbolo de pausa ficam dentro de uma área segura em telas redondas; o título nunca é cortado (nome completo, nome curto ou sem título, conforme o espaço).
- Menus abrem com o título visível no vívoactive 6 e no Venu 4 (antes abriam rolados para baixo).
- Aviso após ação de notificação: "Apague em Hoje" (antes apontava para o item Desfazer).
- Telas ajustadas para relógios de 218 a 466 px e para aparelhos só com dois botões (toque e botões).

### Dados
- Atualizar não apaga nada. Os registros que podiam ser desfeitos na versão anterior entram na lista Hoje com a hora desconhecida ("--:--"). Uma máscara de dias ativos vazia lida do armazenamento vale como todos os dias.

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
