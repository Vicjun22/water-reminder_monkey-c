# Análise de mercado — apps de hidratação para relógio (2026-12-09)

Autor: agente `market-analyst`. Escopo: Connect IQ Store, com foco em Forerunner 255/255 Music/265 e vívoactive 5/6, e referências de fora da Garmin.

**Método.** Os dados da loja vêm da API pública da Connect IQ Store, a mesma que a página do app usa (`apps.garmin.com/api/appsLibraryExternalServices/api/asw/apps/<id>`), e da página de cada app. A compatibilidade foi conferida pelos IDs de aparelho da própria loja: FR255 = 244, FR255 Music = 245, FR265 = 272, vívoactive 5 = 294, vívoactive 6 = 328 ([deviceTypes](https://apps.garmin.com/api/appsLibraryExternalServices/api/asw/deviceTypes)). Avaliações lidas no endpoint `/reviews`: as 30 mais recentes de cada app.

Legenda: **[F]** = fato verificado na fonte citada. **[E]** = estimativa ou impressão do analista.

---

## 1. Tabela de concorrentes

| App (desenvolvedor) | Tipo | Preço / modelo | Nota (nº de avaliações) | Downloads | Nossos 5 aparelhos | Idiomas da página | Última versão | Fonte |
|---|---|---|---|---|---|---|---|---|
| **Hydration Tracking** (Garmin) | App de aparelho | Grátis | 2,7 (1.036) | 5M+ | Sim, os 5 | 8 locales (en, zh, ja, ko, th, id, ms). PT/ES não aparecem na lista. | 2026.10.54, 2026-12-08 | [página](https://apps.garmin.com/apps/d41f9afa-500a-4b58-819f-f418fffd782e), [API](https://apps.garmin.com/api/appsLibraryExternalServices/api/asw/apps/d41f9afa-500a-4b58-819f-f418fffd782e) |
| **Garmin Hydration Tracking** (Garmin) | Widget | Grátis | 2,2 (1.708) | 1M+ | **Não** (nenhum dos 5) | 8 locales, iguais aos acima | 1.3.4, 2025-11-14 | [página](https://apps.garmin.com/apps/6cb03839-6c01-42ac-8acf-6c54801cc9ae), [API](https://apps.garmin.com/api/appsLibraryExternalServices/api/asw/apps/6cb03839-6c01-42ac-8acf-6c54801cc9ae) |
| **Water Tracker PRO — Hydration** (IVAHUB) | Widget + glance + complicações | Pago: teste de 2 dias e depois desbloqueio único por QR code (PayPal/Stripe). O valor não aparece. | 4,7 (82) | 100+ (número da loja) | Sim, os 5 | en, ru, zh_CN, de, fr | 2.5.1, 2026-10-22 | [página](https://apps.garmin.com/apps/6dbe1d32-245c-46b1-9f38-0cc80f8931b2), [API](https://apps.garmin.com/api/appsLibraryExternalServices/api/asw/apps/6dbe1d32-245c-46b1-9f38-0cc80f8931b2), [fórum](https://forums.garmin.com/developer/connect-iq/f/showcase/435208/water-tracker-pro-smart-hydration-for-your-garmin) |
| **DrinkUp – Water Tracker & Reminder** (OkaLabs) | App de aparelho + glance + complicação | Grátis "por enquanto; um preço pequeno pode vir depois" | 5,0 (7) | 1K+ | Sim, os 5 | 28 locales na página; o app diz rodar em 8 idiomas, seguindo o relógio | 1.0.0, 2026-11-11 | [página](https://apps.garmin.com/en-US/apps/9e69bb71-1633-4d23-b724-d31eae24cb28), [API](https://apps.garmin.com/api/appsLibraryExternalServices/api/asw/apps/9e69bb71-1633-4d23-b724-d31eae24cb28) |
| **Hydrop: Water Tracker** (BarisOzcelik) | App de aparelho | Grátis no básico; "Plus" é assinatura no app de iPhone | 5,0 (1) | 10+ | Não conferido (93 aparelhos) | só en | 1.0, 2026-11-19 | [API](https://apps.garmin.com/api/appsLibraryExternalServices/api/asw/apps/50223450-4521-421b-a56c-1f6d1fdbea0d) |
| **Ozmo Hydration** (Ozmo) | Widget | Depende do app Ozmo e funciona melhor com a garrafa inteligente Ozmo. Também aceita registro manual. | não conferido | não conferido | não conferido | — | — | [blog Garmin](https://www.garmin.com/en-US/blog/?p=27238) |
| **Hidratação nativa do relógio** (Garmin) | Glance do sistema | Vem no relógio | — | — | No vívoactive 5, confirmado no manual. Nos demais, não conferido. | — | — | [manual vívoactive 5](https://www8.garmin.com/manuals-apac/webhelp/vivoactive5/EN-SG/GUID-D5FF6EC4-802C-451C-87F9-8B9CE5DFFA9A-9724.html) |

### Funcionalidades declaradas [F]
- **Hidratação nativa / Hydration Tracking (Garmin)**: registro por copo ou recipiente salvo, recipientes personalizáveis, "Auto Increase Goal" nos dias com atividade e alertas ([manual vívoactive 5](https://www8.garmin.com/manuals-apac/webhelp/vivoactive5/EN-SG/GUID-D5FF6EC4-802C-451C-87F9-8B9CE5DFFA9A-9724.html)). Sincroniza com o Garmin Connect.
- **Water Tracker PRO**: meta automática pelo perfil (peso, sexo, minutos ativos); três tipos de lembrete (inteligente "só quando atrasado", por intervalo de 30/60/90/120 min, horário ativo); 4 botões de adição rápida coloridos; configuração **pelo celular** (Garmin Connect); glance, complicações e relatório de 7 dias ([fórum](https://forums.garmin.com/developer/connect-iq/f/showcase/435208/water-tracker-pro-smart-hydration-for-your-garmin)). Permissões: Comunicação, Background, Perfil ([página](https://apps.garmin.com/apps/6dbe1d32-245c-46b1-9f38-0cc80f8931b2)).
- **DrinkUp**: 3 copos na tela (150/250/500 ml, ajustáveis); desfazer; lembretes de 45 min a 3 h **ou só quando atrasado**; botões na notificação (dois tamanhos + "Mais tarde"); pausa no **horário de sono**, no "Não perturbe", no treino e logo depois de abrir o app; pergunta depois de um treino salvo; meta de 33 ml/kg pelo perfil com extra em dias ativos; histórico de 7 dias, média e sequência de metas; glance e complicação; tudo no relógio, sem conta. Lembretes conferidos a cada 15 min. Permissões incluem "Communication & Data Transmission", embora a página diga "no internet" ([página/API](https://apps.garmin.com/api/appsLibraryExternalServices/api/asw/apps/9e69bb71-1633-4d23-b724-d31eae24cb28)).
- **Hydrop**: registro, meta, desfazer o último registro, favorito; lembretes e estatísticas no "Plus", pago pelo iPhone ([API](https://apps.garmin.com/api/appsLibraryExternalServices/api/asw/apps/50223450-4521-421b-a56c-1f6d1fdbea0d)).

### O que os usuários elogiam e reclamam [F, nas avaliações citadas]
- **Hydration Tracking (Garmin, app)** ([avaliações](https://apps.garmin.com/api/appsLibraryExternalServices/api/asw/apps/d41f9afa-500a-4b58-819f-f418fffd782e/reviews?startIndex=0&pageSize=30)):
  - Reclamações: lembretes que não disparam ("set to every hour… only goes off 2 times"); lembretes **durante natação, corrida e direção**; lembrete às 4h da manhã, ignorando o horário de silêncio; poucas opções de intervalo; passos de quantidade pouco práticos (pedido de 100 ml, garrafas de 330 ml); unidade errada (copos); visual datado ("braucht dringend ein Redesign").
  - Elogios: "simples e útil".
- **Garmin Hydration Tracking (widget)** ([avaliações](https://apps.garmin.com/api/appsLibraryExternalServices/api/asw/apps/6cb03839-6c01-42ac-8acf-6c54801cc9ae/reviews?startIndex=0&pageSize=30)):
  - Reclamações: **lentidão** ("Waiting 5+ seconds to see if your input worked", "Performance hog"); sincronização que troca a data ou junta dois dias; gasto de bateria; quantidades fixas.
  - Elogios: meta que se ajusta ao exercício.
- **Water Tracker PRO** ([avaliações](https://apps.garmin.com/api/appsLibraryExternalServices/api/asw/apps/6dbe1d32-245c-46b1-9f38-0cc80f8931b2/reviews?startIndex=0&pageSize=30)):
  - Reclamações: **não sincroniza com o Garmin Connect** (o desenvolvedor responde que a Garmin não deixa apps de terceiros gravar hidratação); meta calculada alta demais para pessoa acima do peso (4.127 ml); lembretes durante a corrida e depois de já ter bebido; relatório difícil de achar e rolar; entrada personalizada só por toque, em passos de 50 ml.
  - Elogios: escolha de recipientes, uso pelos botões físicos, função "inteligente".
- **Fóruns da Garmin** (relatos de 2019–2023, firmware antigo):
  - Água registrada ou subtraída sozinha ([fórum](https://forums.garmin.com/sports-fitness/healthandwellness/f/vivoactive-4-series/288481/automatic-and-incorrect-hydration-recordings)).
  - O glance não zera o dia ([fórum](https://forums.garmin.com/sports-fitness/healthandwellness/f/venu-2/353353/hydration-glance-does-not-reset-daily)).
  - O widget não salva sem Bluetooth ([fórum](https://forums.garmin.com/sports-fitness/sports-fitness/f/venu-sq/282841/venu-sq-hydration-widget-will-not-save-input-without-an-active-bluetooth-connection/1390318)).
  - Avisos de hidratação que não dá para desligar ([fórum](https://forums.garmin.com/sports-fitness/healthandwellness/f/vivoactive-4-series/249463/how-to-stop-hydration-prompts)).
  - A pesquisa não achou threads do Reddit sobre o tema.

### Referências fora da Garmin [F]
- **WaterMinder** (iOS/Apple Watch): nota 4,7 com 36 mil avaliações, Editors' Choice. App de Apple Watch independente, widgets, desafios e medalhas, estatísticas, indicador de "no ritmo", copos personalizados e Apple Health. Freemium com assinatura (ex.: US$ 2,99/mês, US$ 19,99/ano) e teste de 7 dias. Os rótulos de privacidade declaram dados usados para rastrear o usuário e publicidade ([App Store](https://apps.apple.com/us/app/-/id653031147)).
- Vários apps novos de iOS se vendem por **privacidade/offline**: "your water intake data never leaves your devices" (Vyyz) e "works fully offline" (HydroPing) ([lista de busca do iGeeksBlog / App Store](https://www.igeeksblog.com/best-water-reminder-apps-for-apple-watch-iphone/), [Vyyz](https://apps.apple.com/ae/app/vyyz/id6746981331), [HydroPing](https://apps.apple.com/us/app/hydroping/id6769610057)).
- O que se espera de um app "PRO" [E]: registro em 1 toque, ritmo do dia ("estou atrasado?"), conquistas e sequência, estatísticas, lembretes inteligentes e silêncio à noite e no treino.

---

## 2. Lacunas do mercado

1. **Lembretes confiáveis e respeitosos** [F, avaliações acima; E na conclusão]. É a reclamação nº 1 no app da Garmin, com milhões de usuários: lembrete no treino, na natação, de madrugada, ou que some. O app da Garmin, com 5M+ downloads, tem nota 2,7, então há muita gente insatisfeita para conquistar.
2. **Velocidade** [F]. O widget da Garmin é chamado de lento ("slow as molasses"). Registrar em menos de 1 s é uma vantagem perceptível [E].
3. **Funcionar sem celular e sem conta** [F]. A sincronização é fonte de bugs (dias trocados ou perdidos). Água registrada por terceiros não pode ir para o Garmin Connect (resposta do desenvolvedor do Water Tracker PRO). Logo, um app 100% local não perde nada nesse ponto.
4. **Configuração no próprio relógio** [F/E]. O Water Tracker PRO configura tudo pelo celular, e uma avaliação relata configurações que não chegaram ao relógio.
5. **Português e espanhol** [F]. Os apps da Garmin não listam PT/ES nos locales da loja, e o Water Tracker PRO também não. O DrinkUp lista 28 locales.
6. **Meta para pessoas acima do peso** [F]. A meta por peso fica alta demais (reclamação no Water Tracker PRO).
7. **Gamificação real** [E]. Nenhum app Connect IQ encontrado tem medalhas ou marcos. O DrinkUp só mostra "goal streak". No iOS, medalhas e desafios são padrão (WaterMinder).
8. **Lembrete "só se estiver atrasado"** [F]. O DrinkUp e o Water Tracker PRO têm. O app da Garmin não tem, e há pedidos de "smart intervals".

---

## 3. Onde o WaterReminder já se destaca

Comparação com o CLAUDE.md (v0.5.0 implementada; v0.6.0 aprovada).

- **Privacidade verificável** [F para os concorrentes]. As permissões do WaterReminder são só `Background`, `Notifications` e `UserProfile`, **sem Comunicação**. Todos os concorrentes analisados pedem "Communication & Data Transmission", inclusive o DrinkUp, que se diz offline. É um argumento de loja forte e checável pelo usuário na própria página.
- **Silêncio no treino e quando não precisa** [F, CLAUDE.md]: não lembra durante treino, com a meta batida ou se o usuário bebeu há menos de um intervalo. Isso resolve exatamente as maiores reclamações do app da Garmin.
- **Pergunta pós-treino + meta inteligente** (+500 ml/h, teto de +1.500 ml). Só o DrinkUp tem algo parecido.
- **Tudo no relógio, com toque e botões completos.** O FR255 funciona inteiro pelos botões. Usuários do Water Tracker PRO reclamam de entrada só por toque.
- **Desfazer até 5 registros**, garrafa favorita e atalho de segurar START (1,5 s), que dá registro em 1 gesto.
- **Sem teto**: mostra 140%, sem bloquear.
- **Unidades**: Automático/Métrico/Imperial dentro do app. Há reclamação de "unidade errada" no app da Garmin.
- **PT/ES nativos**, com textos validados em 260 px.
- **Sequência + melhor sequência + gráfico semanal** já prontos. Com a v0.6.0 (marcos/medalhas, estatísticas) será o app Connect IQ mais "gamificado" encontrado [E].
- **Leve**: app com cerca de 40 KB estáticos e background com cerca de 5 KB [F, CLAUDE.md]. Os concorrentes pesam de 78 a 294 KB na loja (tamanho do pacote; não é a mesma medida) [F/E].

Onde está **atrás** [F]:
- O DrinkUp pausa no horário de sono e no "Não perturbe" e tem lembrete por ritmo ("só quando atrasado").
- O DrinkUp e o Water Tracker PRO têm **complicação de mostrador**.
- O DrinkUp e o app da Garmin têm botões na notificação com dois tamanhos. O WaterReminder tem um.

---

## 4. Recomendações priorizadas (impacto × esforço)

Esforço estimado [E]; a viabilidade técnica deve ser validada pelo `connectiq-specialist`.

| # | Recomendação | Impacto | Esforço | Por quê |
|---|---|---|---|---|
| 1 | **Lembrete por ritmo** ("só se estiver atrasado"): no background, comparar o total com a meta proporcional ao tempo decorrido da janela (ex.: 14h numa janela 8–22 h → esperado 43%); lembrar só se estiver abaixo. Opção em Notificações: Ritmo / Intervalo. | Alto | Baixo (conta simples, sem chave nova além da opção) | Pedido nas avaliações da Garmin e presente nos dois concorrentes fortes. Combina com "menos notificações = menos bateria". |
| 2 | **Respeitar o "Não perturbe" e o horário de sono** do relógio, se a API expuser (ex.: `System.getDeviceSettings().doNotDisturb`; horário de sono no perfil). | Alto | Baixo a médio (validar a API) | O lembrete de madrugada é reclamação explícita. Pode encurtar a janela automaticamente. |
| 3 | **Página da loja centrada em privacidade e silêncio**: "Sem permissão de comunicação", "Nunca lembra no treino", "Funciona sem celular". Ver a seção 5. | Alto | Muito baixo | É o diferencial mais claro, e ninguém mais o tem verificável. |
| 4 | **Ritmo visível na tela principal e no glance**: marca discreta no anel onde "deveria estar agora". Pode substituir ou complementar o item 7 da v0.6.0. | Médio-alto | Baixo (um traço no anel, sem timer) | Padrão do líder do iOS ("Water Level Indicator") e ausente no Connect IQ. Reforça o lembrete por ritmo. |
| 5 | **Complicação de mostrador** (total do dia em %), se o especialista confirmar a API nos 5 aparelhos e o custo de memória. | Médio | Médio | O DrinkUp e o Water Tracker PRO têm. Ajuda a reter usuários, porque o app fica sempre à vista. |
| 6 | Segundo botão na notificação ("+ copo pequeno" = 1º item rápido, além da garrafa). | Médio | Baixo | O DrinkUp oferece dois tamanhos. |
| 7 | Meta por peso com **teto ou ajuste para IMC alto** (ex.: limitar o peso usado no cálculo, ou um aviso para preferir a meta manual). | Médio | Baixo | Reclamação real no concorrente. Hoje temos 35 ml/kg com teto de 6.000 ml. |
| 8 | Manter o app **gratuito** no lançamento 1.0.0. | Alto (aquisição) | — | [E] Concorrente pago tem cerca de 100 downloads; o grátis da Garmin tem 5M+. Sem conexão, o app nem conseguiria validar compra. |

Não recomendado [E]:
- Sincronizar com o Garmin Connect: a Garmin não permite gravar hidratação por terceiros, segundo o desenvolvedor do Water Tracker PRO, e isso quebraria o princípio de ser 100% offline.
- Tipos de bebida múltiplos: custo de memória e de UI, com pouco pedido no Connect IQ.

### Prioridade dentro do pacote v0.6.0 [E]
- **Subir**: item 6 (notificação noturna) e item 7 (glance mais vivo). Mexem no que o usuário vê todo dia e no tema nº 1 do mercado (lembretes). No item 7, trocar ou complementar com o marcador de ritmo (recomendação 4).
- **Manter**: item 1 (marcos) e item 4 (falta pouco para o recorde). São gamificação barata e sem concorrente no Connect IQ.
- **Baixar ou adiar**: item 5 (histórico de 30 dias em calendário). Tem o maior custo de memória e de migração no FR255 e nenhum pedido no mercado (as reclamações são sobre o relatório de 7 dias ser difícil de achar, não curto). Item 3 (valor ao selecionar a barra) é baixo impacto.
- **Encaixar antes da 1.0.0**: o lembrete por ritmo e o DND/sono (recomendações 1 e 2), mais importantes para a nota da loja do que estatísticas.

---

## 5. Sugestões para a página da loja

Os textos são originais; não copiar frases de concorrentes.

**Palavras-chave** (título e descrição, nos 3 idiomas):
- EN: water reminder, hydration, drink water, water tracker, offline, privacy, no phone, streak, Forerunner, vivoactive.
- PT: lembrete de água, hidratação, beber água, sem celular, privacidade, sequência, metas.
- ES: recordatorio de agua, hidratación, beber agua, sin móvil, privacidad, racha, meta.

**Argumentos** (ordem sugerida):
1. **Nada sai do seu relógio.** O app não pede permissão de comunicação; confira na lista de permissões desta página. Sem conta, sem celular.
2. **Lembra na hora certa, e só nela.** Nunca durante o treino, nem depois que você bateu a meta, nem logo depois de você beber.
3. **Um gesto para registrar**: segure START (ou a tela) e a sua garrafa está anotada. Desfazer em um toque.
4. **Meta que acompanha o seu treino**: mais água nos dias de treino e a pergunta "bebeu durante o treino?" ao terminar.
5. **Sequências e medalhas** para criar o hábito (v0.6.0).
6. **Feito para botões e toque**: o Forerunner 255 funciona inteiro pelos botões.
7. ml/oz, kg/lb; português, inglês e espanhol.

**Capturas de tela** [E]: tela principal com anel em 140% e sequência; glance no carrossel; notificação com o botão "+500 ml"; tela de medalhas. Mostrar um Forerunner (botões) e um vívoactive (toque).

**Aviso de privacidade**: uma frase curta no topo da descrição (pedida na Etapa 5).
