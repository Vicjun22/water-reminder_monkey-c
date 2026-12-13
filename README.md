# Water Reminder (Connect IQ)

Este repositório contém o **Water Reminder**, um aplicativo de lembrete de água para relógios Garmin, desenvolvido em **Monkey C** com o SDK Connect IQ. O foco é registrar o consumo de água em poucos cliques, lembrar o usuário de beber água ao longo do dia e manter uma sequência de dias com a meta batida, tudo com aparência de aplicativo nativo Garmin.

O aplicativo é **100% offline**: não usa internet, não se conecta ao celular e nenhum dado sai do relógio.

Disponível na [Connect IQ Store](https://apps.garmin.com/apps/13c511b6-91db-4944-96fe-d0f0e259b564).

## Objetivo

O objetivo deste projeto é construir um aplicativo de hidratação completo e com qualidade de loja para o ecossistema Garmin Connect IQ, com telas adaptadas a cada tamanho de tela redonda, suporte a botões e toque, seis idiomas e o menor consumo possível de bateria e memória.

## Funcionalidades

- Tela principal com o total bebido / meta do dia, anel de progresso, percentual real (inclusive acima de 100%) e sequência de dias
- Registro de água pela garrafa favorita, quantidades rápidas (até 6, editáveis em Ajustes → Quantidades) ou quantidade personalizada
- Atalho: segurar START por 1,5 s (ou toque longo na tela) adiciona a garrafa favorita
- Desfazer: aviso de 4 s logo após cada registro (BACK ou toque desfaz)
- Lista **Hoje**: cada registro do dia com a hora; qualquer um pode ser apagado
- Meta diária pelo peso (35 ml por kg), manual ou inteligente (+500 ml por hora de treino, até +1.500 ml por dia)
- Animações com vibração ao bater a meta do dia e ao alcançar a melhor sequência; som de cada conquista à escolha do usuário (Ajustes → Sons), em todos os relógios menos vívoactive 5/6
- Conquistas em 5 páginas com scroll infinito: sequências (e quanto falta para o recorde), gráfico de 7 dias com a linha da meta, calendário de 30 dias, medalhas (7, 30, 100 e 365 dias; 100 L bebidos) e estatísticas
- Lembretes com o app fechado: horário padrão (8h às 22h, de 1 em 1 hora) ou personalizado, com os botões "+ garrafa" e "+ copo pequeno" direto na notificação; dias ativos da semana e "Pausar hoje"
- Lembretes inteligentes: por ritmo (só quando você está atrasado), silenciosos em "Não perturbe", no horário de sono, durante um treino, depois que a meta foi batida e logo após um registro
- **Só no pulso** (opcional, desligado por padrão): sem lembretes com o relógio fora do pulso ou carregando
- Resumo da noite, 1 hora antes do fim dos lembretes: quanto falta para a meta ou para um novo recorde
- Marcador de ritmo no anel e no glance: onde você deveria estar agora
- Pergunta pós-treino para registrar a água bebida durante a atividade
- Glance com o resumo do dia, o ritmo e o próximo lembrete no carrossel de widgets
- Complicação para mostradores compatíveis (Face It e mostradores Connect IQ) com o progresso do dia
- Unidades ml/kg ou oz/lb: automático (segue o relógio), métrico ou imperial
- Virada automática do dia, mesmo com o app aberto à meia-noite ou fechado por vários dias
- Dados preservados ao atualizar o aplicativo (migração automática entre versões)
- Navegação completa por botões e por toque

## Dispositivos compatíveis

65 relógios com Connect IQ API 5.1.0 ou superior (telas de 218 a 466 px, MIP e AMOLED, com e sem toque). A lista exata está no `manifest.xml`.

| Família     | Modelos |
| ----------- | ------- |
| Forerunner  | 70, 165 / 165 Music, 170 / 170 Music, 255 / 255 Music, 255S / 255S Music, 265 / 265S, 570 (42 e 47 mm), 955, 965, 970 |
| fēnix       | 7 / 7S / 7X (e Pro, Pro sem Wi-Fi), 8 (43 / 47 mm, Pro, Solar), 9 (43 / 47 mm, Pro, Pro Solar), fēnix E |
| epix        | epix (Gen 2), epix Pro (42 / 47 / 51 mm) |
| Enduro      | 3, 4 |
| Instinct    | Instinct 3 AMOLED (45 / 50 mm) |
| MARQ        | MARQ (Gen 2), MARQ Aviator (Gen 2), MARQ (Gen 3) |
| D2          | Mach 1, Mach 2, Mach 2 Pro |
| Descent     | G2, Mk3 (43 / 51 mm) |
| Venu        | Venu 3 / 3S, Venu 4 (41 / 45 mm) |
| vívoactive  | 5, 6 |
| Approach    | S50, S70 (42 / 47 mm), S72 (43 / 47 mm) |

No FR255 e em outros aparelhos sem toque, tudo funciona pelos botões. Sons de conquista em todos os relógios menos vívoactive 5 e 6; as melodias próprias só nos relógios com beeper confirmado.

## Idiomas

O aplicativo segue o idioma do relógio: **Inglês**, **Português**, **Espanhol**, **Alemão**, **Francês** e **Italiano**. Para qualquer outro idioma, o aplicativo é exibido em inglês.

## Tecnologias

| Tecnologia     | Versão     | Documentação                                                 |
| -------------- | ---------- | ------------------------------------------------------------ |
| Monkey C       | SDK 9.3.0  | [Connect IQ Docs](https://developer.garmin.com/connect-iq/)  |
| Connect IQ SDK | 9.3.0      | [SDK Download](https://developer.garmin.com/connect-iq/sdk/) |
| API mínima     | 5.1.0      | [API Docs](https://developer.garmin.com/connect-iq/api-docs/) |
| VS Code        | Última     | [VS Code Docs](https://code.visualstudio.com/docs)           |
| Java           | JDK 17     | [Java Docs](https://docs.oracle.com/en/java/javase/17/)      |

## Desenvolvimento

### Primeiros Passos:

Para iniciar o desenvolvimento, certifique-se de ter o **VS Code** com a extensão oficial **Monkey C** da Garmin, o **Connect IQ SDK** (pelo SDK Manager, com os dispositivos acima baixados) e uma **chave de desenvolvedor** configurada na extensão. Em seguida:

1. Abra a pasta do projeto no VS Code.
2. Pressione `Ctrl+F5` e escolha o dispositivo para compilar e rodar no simulador.
3. Para trocar o idioma, use o menu do simulador **Settings → Language**.
4. Para disparar um lembrete sem esperar o intervalo, use **Simulation → Background Events → Temporal Event**.

### Compilação pela linha de comando:

```bash
# Compilar para um dispositivo
monkeyc -d fr265 -f monkey.jungle -o bin/WaterReminder.prg -y <caminho>/developer_key -l 3 -w

# Rodar no simulador (com o simulador aberto)
monkeydo bin/WaterReminder.prg fr265
```

## Testes

A lógica de datas, sequência, meta, lembretes e migração de dados tem testes unitários em `source/WaterLogicTest.mc`:

```bash
# Compilar com os testes e rodar no simulador
monkeyc -d fr255 -f monkey.jungle -o bin/test.prg -y <caminho>/developer_key -l 3 -t
monkeydo bin/test.prg fr255 /t
```

## Build

Para gerar o pacote da Connect IQ Store, use no VS Code `Ctrl+Shift+P` → `Monkey C: Export Project`, ou pela linha de comando:

```bash
monkeyc -e -f monkey.jungle -o dist/WaterReminder.iq -y <caminho>/developer_key -r -l 3 -w
```

O arquivo `.iq` gerado é o que deve ser enviado no Developer Dashboard da Garmin (a pasta `dist/` fica fora do git).

## A organização do repositório

```text
water-reminder_monkey-c
├─ .claude
│  └─ agents
├─ .github
├─ docs
│  ├─ art
│  ├─ audits
│  ├─ market
│  ├─ reviews
│  ├─ screens
│  ├─ store
│  └─ tests
├─ resources
├─ resources-por / -spa / -deu / -fre / -ita
├─ resources-icon54 … resources-icon70
├─ source
├─ CHANGELOG.md
├─ CLAUDE.md
├─ LICENSE
├─ manifest.xml
└─ monkey.jungle
```

Onde:
- `.claude/agents` contém a equipe de agentes de IA usada no desenvolvimento (especialista Connect IQ, designer, programador, tester, auditores e outros), e o `CLAUDE.md` contém a especificação que todos seguem.
- `.github` contém os modelos de issue e Pull Request, o CODEOWNERS e a verificação automática dos textos.
- `docs` contém a documentação do projeto:
  - `art` contém o ícone do aplicativo em SVG e o script que gera os ícones em cada tamanho.
  - `audits` contém os relatórios de auditoria de segurança e de performance.
  - `market` contém as análises de mercado (concorrentes e oportunidades).
  - `reviews` contém as revisões de código limpo.
  - `tests` contém os relatórios de teste no simulador.
  - `screens` contém as especificações de cada tela (layout, navegação por botão e toque, textos).
  - `store` contém os textos da página da loja nos 6 idiomas.
  - `strings.md` contém a tabela de textos nos seis idiomas e os limites de caracteres.
  - `history.md` guarda o histórico completo das decisões até a 1.2.0; os pareceres técnicos de cada versão ficam em arquivos próprios (ex.: `sounds-1.2.0.md`, `offwrist-1.3.0.md`).
  - `token-economy.md` reúne as regras para gastar menos tokens no desenvolvimento com agentes.
  - `extending.md` explica como adicionar novos dispositivos e novos idiomas.
- `resources` contém os textos em inglês (idioma padrão) e o ícone base.
- `resources-por`, `-spa`, `-deu`, `-fre` e `-ita` contêm os textos em português, espanhol, alemão, francês e italiano.
- `resources-iconNN` contém o ícone em cada tamanho (54 a 70 px), escolhido por dispositivo no `monkey.jungle`.
- `source` contém o código Monkey C:

```text
source/
├── WaterReminderApp.mc    # Ponto de entrada do aplicativo
├── MainView.mc            # Tela principal (progresso, sequência, animações)
├── MainDelegate.mc        # Botões e toque da tela principal
├── AddWaterMenu.mc        # Menu de adicionar água
├── TodayLog.mc            # Lista Hoje (registros do dia, apagar)
├── QuickMenu.mc           # Ajustes → Quantidades
├── GoalPickerView.mc      # Seletor de valores (peso, meta, quantidade)
├── GoalPickerDelegate.mc  # Botões e toque do seletor
├── OptionsMenu.mc         # Menu de opções e submenu Meta
├── AchievementsView.mc    # Tela de conquistas
├── SettingsMenu.mc        # Menu de ajustes
├── NotifMenu.mc           # Menu de notificações
├── SoundsMenu.mc          # Ajustes → Sons (escolha e prévia)
├── Store.mc               # Persistência, validação e migração de dados
├── WaterLogic.mc          # Regras de dia, sequência e meta (sem interface)
├── Reminder.mc            # Regras dos lembretes (usado em segundo plano)
├── ReminderService.mc     # Serviço de lembretes em segundo plano
├── Wrist.mc               # Detecção de relógio fora do pulso (Só no pulso)
├── Feedback.mc            # Vibração e sons
├── Units.mc               # Conversão ml/oz e kg/lb
├── Publish.mc             # Complicação de mostrador (progresso do dia)
├── Workouts.mc            # Leitura dos treinos (meta inteligente e pós-treino)
├── WaterGlance.mc         # Glance (resumo no carrossel de widgets)
├── Caps.mc                # Recursos disponíveis por dispositivo
├── Ui.mc                  # Paleta, fontes e utilitários de desenho
└── WaterLogicTest.mc      # Testes unitários
```

## Privacidade

O aplicativo não se conecta à internet nem ao celular, e todos os dados ficam salvos somente no relógio. Ele usa quatro permissões:

| Permissão     | Para quê                                                                          |
| ------------- | --------------------------------------------------------------------------------- |
| Background    | Lembretes e pergunta pós-treino com o app fechado                                 |
| Notifications | Mostrar os lembretes e a pergunta pós-treino                                      |
| UserProfile   | Ler apenas o início e a duração dos treinos (meta inteligente e pós-treino) e o horário de sono (silenciar lembretes). Só o horário de início do último treino contado fica salvo no relógio, para não contá-lo duas vezes; nada é exibido nem sai do relógio |
| ComplicationPublisher | Publicar o progresso do dia em % para os mostradores que você escolher |

O ajuste opcional **Só no pulso** lê a frequência cardíaca do próprio relógio só na hora do lembrete, sem gravar nem enviar, e não precisa de permissão extra. Detalhes em [PRIVACY.md](PRIVACY.md).

## Próximas versões

- [x] Publicação na Connect IQ Store (1.0.0 em diante), com página nos 6 idiomas
- [ ] Testes em relógios reais (Só no pulso, sons no Forerunner 265, ordem dos botões)
- [ ] "Por que não lembrou?": explicar no relógio por que um lembrete não saiu
- [ ] Convite de avaliação na tela Versão

## Histórico de versões

As mudanças de cada versão estão no [CHANGELOG](CHANGELOG.md).

## Licença

Todos os direitos reservados. O código está disponível somente para consulta e estudo; veja a [LICENSE](LICENSE).

## Contribuição

Fique à vontade para abrir `issues` com sugestões, melhorias ou reportar erros. Você também pode abrir um `Pull Request` com contribuições.

## Contato

Para mais informações ou dúvidas, entre em contato:

- **Email:** vicjun22@gmail.com
- **LinkedIn:** [Victor Elias Ross Jr.](https://www.linkedin.com/in/victor-elias-ross-jr/)

---

Espero que este projeto ajude no seu aprendizado em Monkey C e no desenvolvimento para o ecossistema Garmin Connect IQ!

Atenciosamente,
