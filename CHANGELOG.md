# Histórico de versões

Todas as mudanças relevantes do **Water Reminder** são registradas aqui.
O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e as versões seguem o [Versionamento Semântico](https://semver.org/lang/pt-BR/).

## [0.5.0] - 2026-12-09

### Adicionado
- Ajustes → **Unidades**: Automático (segue o relógio, padrão), Métrico (ml, kg) ou Imperial (oz, lb). Vale para o app, o glance e o lembrete. Trocar a unidade só muda a exibição: nenhum valor salvo é convertido.
- Conquistas em duas páginas: sequências (número maior) e gráfico dos últimos 7 dias, com indicador de página. DOWN / deslizar para cima vai para a página 2; UP / deslizar para baixo volta; START ou toque alternam; BACK sai de qualquer página.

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
