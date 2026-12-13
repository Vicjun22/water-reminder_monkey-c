# Avaliação do beta-user — v1.3.0

Fonte: spec 09 (seção v1.3.0), docs/strings.md, docs/tests/v1.3.0.md. Sem relógio. Gravado pelo comandante (o agente não tem escrita).

## Impede o uso
Nada.

## Atrapalha
1. Entre 10 min e 2 h sem FC o background já não lembra, mas o menu ainda diz "Usa FC no pulso". Sugestão: mesma janela, ou 30 min no background.
2. Ninguém descobre por que o lembrete não veio (pulso, carregando, sono, treino, ritmo, pausa). Glance mostra "Próximo: HH:MM" mesmo quando o ajuste vai bloquear. Sugestão mínima: "Fora do pulso" no glance; completa: "Por que não lembrou?" (1.3/A1).
3. "Só no pulso" / "Usa FC no pulso" explicam o mecanismo, não o efeito. Sugestão: dizer o efeito.
4. "Carregando" também silencia, e nenhum texto diz isso.

## Aviso "Sem FC no pulso"
Ajuda no toast ao ligar; soa como defeito e não diz o que fazer ("Sem FC: sem lembretes"); ensinar na loja a ligar a FC. DE/FR telegráficos; nomes DE/FR pouco claros. O toast tem de sumir sozinho no relógio real (no simulador fica preso).

## Seria legal
Pássaro/Alerta: escrever "agora disponíveis", não "agora tocam" (ninguém ouviu). Desligado por padrão está certo. Faltou testar EN e fr255s.

## Página da loja (1.3.0)
Frase de efeito ("Opcional: sem lembretes com o relógio fora do pulso ou carregando. Nada sai do relógio."), onde fica e que vem desligado, aviso de que a FC no pulso precisa estar ligada, FAQ "Liguei 'Só no pulso' e não recebo lembretes".

## Decisões do comandante
1. Mantidas as janelas 10 min (background) e 2 h (aviso): quem abre o menu está com o relógio, logo com FC; o aviso existe para o sensor desligado.
2. Glance não muda (quem olha o glance está com o relógio). Explicação completa fica para "Por que não lembrou?".
3 e 4. Aceitos: sub-rótulo diz o efeito incluindo carregando; aviso diz a consequência; revisão de DE/FR.
Loja: aceita integralmente, com "disponíveis" para os sons.
