# Página da loja (Connect IQ Store), versão 1.0.0

Autor: agente `localization`. Data: 2026-12-09.
Fontes: CLAUDE.md, README.md, CHANGELOG.md (0.4.2 a 0.6.0), `docs/market/2026-12-09-hidratacao.md`, `manifest.xml` e os `strings.xml` dos 3 idiomas.

Como usar este arquivo:
- Cada campo está em um bloco de texto pronto para copiar e colar no Developer Dashboard. A loja não interpreta markdown: os blocos usam só parágrafos, títulos em maiúsculas e listas com "•".
- Inglês é o idioma principal da página; português (Brasil) e espanhol (neutro) entram como traduções.
- Os nomes de telas e ajustes citados são os mesmos que aparecem no app em cada idioma (ex.: EN "Smart goal" / PT e ES "Meta dinâmica"; EN "Streak" / PT "Sequência" / ES "Racha").
- Nenhum concorrente é citado. Só aparecem funcionalidades que existem na versão atual.

## Observações para revisão (antes de publicar)

1. **UserProfile, "nada é gravado"**: o horário de sono de fato não é gravado nem exibido. Do histórico de atividades, porém, o app grava no relógio o **início do último treino já contado** (`K_SMART_LAST`, em `Store.mc`), para não somar o mesmo treino duas vezes na meta dinâmica. Por isso os textos abaixo dizem que "nenhum dado do perfil é exibido nem sai do relógio" e que o app "guarda no relógio só o horário de início do último treino já contado". O README (seção Privacidade) ainda diz "nada é gravado nem exibido"; vale ajustar lá também (não alterei, fora do escopo).
2. **Segurar START nos vívoactive**: segurar o botão de cima ainda não foi validado no relógio real (CLAUDE.md). O texto diz "segure START (ou toque e segure a tela)"; o toque longo cobre os vívoactive de qualquer jeito.
3. **Complicação**: escrita como "para mostradores compatíveis, como o Face It e mostradores Connect IQ que aceitam complicações". Não prometemos os mostradores nativos da Garmin.
4. **Forerunner 265 Music**: o README diz que usa o mesmo ID do FR265; o CLAUDE.md diz que não existe no SDK. A lista de aparelhos abaixo segue o pedido (5 aparelhos). A própria loja mostra a lista oficial a partir do manifest.
5. **Termos de sistema**: PT "Não perturbe", ES "No molestar" (nomes usados nos relógios Garmin). Glance: PT "resumo (glance)", ES "vistazo (glance)". Mostrador: ES "esfera", como no Garmin em espanhol.

---

## 1. Nome

| Idioma | Nome |
|---|---|
| EN | Water Reminder |
| PT | Water Reminder |
| ES | Water Reminder |

---

## 2. Descrição curta (≤ 80 caracteres)

| Idioma | Texto | Caracteres |
|---|---|---|
| EN | Smart water reminders and fast logging. 100% offline, no phone needed. | 70 |
| PT | Lembretes inteligentes e registro rápido de água. Sem internet, sem celular. | 76 |
| ES | Recordatorios inteligentes y registro rápido de agua. Sin internet ni teléfono. | 79 |

Caso crítico: ES está a 1 caractere do limite. Alternativa mais curta, se o campo contar diferente: "Recordatorios inteligentes y registro rápido de agua. Sin internet." (67).
PT evita "offline" na frase curta (termo comum, mas "sem internet" é mais direto); a descrição completa usa "100% offline" como marca do app.

---

## 3. Descrição completa

### EN

```text
Water Reminder helps you drink enough water every day, right from your wrist. Log a drink with one press, get reminders only when you need them, and build a streak of days with your goal reached.

Everything runs on the watch: no phone, no internet, no account. Nothing leaves your watch.

QUICK LOGGING
• Hold START for 1.5 seconds (or touch and hold the screen) to add your favorite bottle
• Or open Add water and choose your bottle, a quick amount or a custom amount
• Logged by mistake? Undo right after logging, or undo up to 5 entries of the day from the menu
• Main screen with today's total, your goal, a progress ring and your real percentage, even above 100%

SMART REMINDERS
• Reminders work with the app closed: every hour from 8 AM to 10 PM, or your own start, end and interval (30 min to 3 h)
• Pace mode (on by default): you're reminded only when you're behind the expected pace for the day
• Silent during workouts, in Do Not Disturb, during your sleep hours, after you reach your goal and right after you log a drink
• Log your bottle straight from the reminder with the "+" button
• Evening summary, 1 hour before reminders end: how much is left to reach your goal, or that a new streak record is within reach. At most once a day, and only if the goal isn't reached yet

GOALS THAT FOLLOW YOUR TRAINING
• Daily goal by weight (35 ml per kg) or set manually
• Smart goal (optional): adds 500 ml per hour of workout, up to 1,500 ml per day
• After a workout, a notification asks if you drank during it, with a button to log your bottle

ACHIEVEMENTS
• Current and best streak, with a heads-up when your record is close
• Last 7 days chart with your goal line, and a 30-day calendar
• Milestones: 7, 30, 100 and 365-day streaks, and 100 L of water
• Stats: 7-day average, lifetime total, days with goal reached in the last 30 days and your best day
• Animation and vibration when you reach your goal or a new record (plus sounds on Forerunner)

ALWAYS IN SIGHT
• Glance with today's summary, your pace and the time of the next reminder
• Pace marker on the ring and in the glance: where you should be right now
• Complication with today's progress (%) for compatible watch faces, such as Face It and Connect IQ faces that support complications

MADE FOR YOUR WATCH
• Full control with buttons and with touch: on the Forerunner 255, everything works with the buttons
• ml/kg or oz/lb: automatic (follows your watch), metric or imperial
• English, Portuguese and Spanish, following your watch language
• The day rolls over on its own, even with the app open at midnight
• Your data is kept when the app is updated

COMPATIBLE DEVICES
Forerunner 255, Forerunner 255 Music, Forerunner 265, vívoactive 5, vívoactive 6

HOW TO USE
1. Open Water Reminder from the glance or from the app list.
2. Press START (or tap the center of the screen) to add water.
3. Press DOWN, swipe up or tap "More" to open Options: goal, achievements and settings.

PRIVACY
Water Reminder is 100% offline. It never connects to your phone or to the internet, and nothing leaves your watch. The app does not request the communication permission: you can check the permission list on this page.
• Background: reminders while the app is closed
• Notifications: show the reminders
• User profile: reads only the start time and duration of your workouts (smart goal and post-workout question) and your sleep hours (to keep reminders silent). Nothing is shown and nothing leaves the watch
• Complication publisher: shares only today's progress (%) with the watch faces you choose
```

### PT

```text
O Water Reminder ajuda você a beber água suficiente todos os dias, direto do pulso. Registre em um clique, receba lembretes só quando precisa e mantenha uma sequência de dias com a meta batida.

Tudo funciona no relógio: sem celular, sem internet, sem conta. Nenhum dado sai do relógio.

REGISTRO RÁPIDO
• Segure START por 1,5 segundo (ou toque e segure a tela) para adicionar sua garrafa favorita
• Ou abra Beber água e escolha sua garrafa, uma quantidade rápida ou uma quantidade personalizada
• Registrou sem querer? Desfaça logo depois do registro ou desfaça até 5 registros do dia pelo menu
• Tela principal com o total de hoje, a meta, um anel de progresso e o percentual real, inclusive acima de 100%

LEMBRETES INTELIGENTES
• Os lembretes funcionam com o app fechado: de hora em hora das 8h às 22h, ou com início, fim e intervalo escolhidos por você (de 30 min a 3 h)
• Por ritmo (ligado por padrão): você só é lembrado quando está atrás do ritmo esperado para o dia
• Silêncio durante treinos, no "Não perturbe", no horário de sono, depois que a meta foi batida e logo após um registro
• Registre sua garrafa direto no lembrete, pelo botão "+"
• Resumo da noite, 1 hora antes do fim dos lembretes: quanto falta para a meta ou se um novo recorde de sequência está ao seu alcance. No máximo uma vez por dia e só se a meta ainda não foi batida

METAS QUE ACOMPANHAM SEU TREINO
• Meta diária pelo peso (35 ml por kg) ou manual
• Meta dinâmica (opcional): soma 500 ml por hora de treino, até 1.500 ml por dia
• Ao terminar um treino, uma notificação pergunta se você bebeu água durante ele, com um botão para registrar sua garrafa

CONQUISTAS
• Sequência atual e melhor sequência, com aviso quando o recorde está perto
• Gráfico dos últimos 7 dias com a linha da meta e calendário de 30 dias
• Medalhas: sequências de 7, 30, 100 e 365 dias e 100 L de água
• Estatísticas: média dos últimos 7 dias, total bebido, dias com meta batida nos últimos 30 dias e seu melhor dia
• Animação e vibração ao bater a meta ou um novo recorde (e sons nos Forerunner)

SEMPRE À VISTA
• Resumo (glance) com o dia de hoje, seu ritmo e o horário do próximo lembrete
• Marcador de ritmo no anel e no resumo: onde você deveria estar agora
• Complicação com o progresso do dia (%) para mostradores compatíveis, como o Face It e mostradores Connect IQ que aceitam complicações

FEITO PARA O SEU RELÓGIO
• Controle completo por botões e por toque: no Forerunner 255, tudo funciona pelos botões
• ml/kg ou oz/lb: automático (segue o relógio), métrico ou imperial
• Português, inglês e espanhol, conforme o idioma do relógio
• O dia vira sozinho, mesmo com o app aberto à meia-noite
• Seus dados são mantidos quando o app é atualizado

APARELHOS COMPATÍVEIS
Forerunner 255, Forerunner 255 Music, Forerunner 265, vívoactive 5, vívoactive 6

COMO USAR
1. Abra o Water Reminder pelo resumo (glance) ou pela lista de apps.
2. Aperte START (ou toque no centro da tela) para adicionar água.
3. Aperte DOWN, deslize para cima ou toque em "Mais" para abrir as Opções: meta, conquistas e ajustes.

PRIVACIDADE
O Water Reminder é 100% offline. Ele nunca se conecta ao celular nem à internet, e nenhum dado sai do relógio. O app não pede a permissão de comunicação: confira na lista de permissões desta página.
• Background (segundo plano): lembretes com o app fechado
• Notificações: mostrar os lembretes
• Perfil do usuário: lê só o início e a duração dos treinos (meta dinâmica e pergunta pós-treino) e o horário de sono (para silenciar os lembretes). Nada é exibido e nada sai do relógio
• Publicação de complicação: compartilha só o progresso do dia (%) com os mostradores que você escolher
```

### ES

```text
Water Reminder te ayuda a beber suficiente agua todos los días, desde tu muñeca. Registra con una sola pulsación, recibe recordatorios solo cuando los necesitas y mantén una racha de días con la meta cumplida.

Todo funciona en el reloj: sin teléfono, sin internet, sin cuenta. Ningún dato sale del reloj.

REGISTRO RÁPIDO
• Mantén pulsado START 1,5 segundos (o mantén el dedo en la pantalla) para añadir tu botella favorita
• O abre Añadir agua y elige tu botella, una cantidad rápida o una cantidad personalizada
• ¿Te equivocaste? Deshaz justo después de registrar o deshaz hasta 5 registros del día desde el menú
• Pantalla principal con el total de hoy, la meta, un anillo de progreso y el porcentaje real, incluso por encima del 100 %

RECORDATORIOS INTELIGENTES
• Los recordatorios funcionan con la app cerrada: cada hora de 8:00 a 22:00, o con el inicio, el fin y el intervalo que elijas (de 30 min a 3 h)
• Por ritmo (activado por defecto): solo te avisa cuando vas por detrás del ritmo esperado del día
• Silencio durante los entrenamientos, en "No molestar", en tu horario de sueño, después de cumplir la meta y justo después de un registro
• Registra tu botella directamente desde el recordatorio con el botón "+"
• Resumen de la noche, 1 hora antes del fin de los recordatorios: cuánto falta para la meta o si un nuevo récord de racha está a tu alcance. Como máximo una vez al día y solo si la meta aún no se ha cumplido

METAS QUE SIGUEN TU ENTRENAMIENTO
• Meta diaria según tu peso (35 ml por kg) o manual
• Meta dinámica (opcional): suma 500 ml por hora de entrenamiento, hasta 1500 ml al día
• Al terminar un entrenamiento, una notificación te pregunta si bebiste durante él, con un botón para registrar tu botella

LOGROS
• Racha actual y mejor racha, con un aviso cuando el récord está cerca
• Gráfico de los últimos 7 días con la línea de la meta y calendario de 30 días
• Medallas: rachas de 7, 30, 100 y 365 días y 100 L de agua
• Estadísticas: promedio de los últimos 7 días, total bebido, días con la meta cumplida en los últimos 30 días y tu mejor día
• Animación y vibración al cumplir la meta o lograr un nuevo récord (y sonidos en los Forerunner)

SIEMPRE A LA VISTA
• Vistazo (glance) con el resumen de hoy, tu ritmo y la hora del próximo recordatorio
• Marcador de ritmo en el anillo y en el vistazo: dónde deberías estar ahora
• Complicación con el progreso del día (%) para esferas compatibles, como Face It y esferas Connect IQ que admiten complicaciones

HECHO PARA TU RELOJ
• Control completo con botones y con pantalla táctil: en el Forerunner 255, todo funciona con los botones
• ml/kg u oz/lb: automático (según el reloj), métrico o imperial
• Español, inglés y portugués, según el idioma del reloj
• El día cambia solo, incluso con la app abierta a medianoche
• Tus datos se conservan al actualizar la app

DISPOSITIVOS COMPATIBLES
Forerunner 255, Forerunner 255 Music, Forerunner 265, vívoactive 5, vívoactive 6

CÓMO USAR
1. Abre Water Reminder desde el vistazo (glance) o desde la lista de apps.
2. Pulsa START (o toca el centro de la pantalla) para añadir agua.
3. Pulsa DOWN, desliza hacia arriba o toca "Más" para abrir Opciones: meta, logros y ajustes.

PRIVACIDAD
Water Reminder es 100 % sin conexión. Nunca se conecta al teléfono ni a internet, y ningún dato sale del reloj. La app no pide el permiso de comunicación: puedes comprobarlo en la lista de permisos de esta página.
• Background (segundo plano): recordatorios con la app cerrada
• Notificaciones: mostrar los recordatorios
• Perfil de usuario: lee solo el inicio y la duración de los entrenamientos (meta dinámica y pregunta después del entrenamiento) y tu horario de sueño (para silenciar los recordatorios). No se muestra nada y nada sale del reloj
• Publicación de complicaciones: comparte solo el progreso del día (%) con las esferas que elijas
```

Notas de formato:
- Números: EN "1,500 ml", "1.5 seconds"; PT "1.500 ml", "1,5 segundo"; ES "1500 ml" (norma RAE: sem separador em 4 dígitos), "1,5 segundos", "100 %" com espaço.
- Horários: EN "8 AM to 10 PM"; PT "8h às 22h"; ES "8:00 a 22:00".
- "Logged by mistake?" / "Registrou sem querer?" / "¿Te equivocaste?" se referem ao desfazer (até 5 registros do dia).

---

## 4. Privacidade e permissões

Texto para o campo de privacidade (ou para o fim da descrição, se a loja não tiver campo próprio). O mesmo conteúdo está em `PRIVACY.md`.

### EN

```text
Water Reminder is 100% offline. It never connects to your phone or to the internet, has no account and no ads, and nothing leaves your watch. All data (water logged, goal, streaks, history and settings) is stored only on the watch.

Permissions and why the app uses them:
• Background: lets reminders and the post-workout question work while the app is closed.
• Notifications: shows the reminders, the evening summary and the post-workout question.
• User profile: reads only the start time and duration of your workouts (for the smart goal and the post-workout question) and the sleep hours set on your watch (to keep reminders silent while you sleep). Your sleep hours are never stored or shown. From workouts, the app keeps on the watch only the start time of the last workout already counted, so it isn't counted twice. Nothing from your profile is shown or leaves the watch.
• Complication publisher: shares only today's progress (%) with the watch faces you choose to use. No other data is shared.
```

### PT

```text
O Water Reminder é 100% offline. Ele nunca se conecta ao celular nem à internet, não tem conta nem anúncios, e nenhum dado sai do relógio. Todos os dados (água registrada, meta, sequências, histórico e ajustes) ficam salvos só no relógio.

Permissões e para que o app as usa:
• Background (segundo plano): permite que os lembretes e a pergunta pós-treino funcionem com o app fechado.
• Notificações: mostra os lembretes, o resumo da noite e a pergunta pós-treino.
• Perfil do usuário: lê só o início e a duração dos treinos (para a meta dinâmica e a pergunta pós-treino) e o horário de sono configurado no relógio (para silenciar os lembretes enquanto você dorme). O horário de sono nunca é gravado nem exibido. Dos treinos, o app guarda no relógio só o horário de início do último treino já contado, para não contá-lo duas vezes. Nenhum dado do perfil é exibido nem sai do relógio.
• Publicação de complicação: compartilha só o progresso do dia (%) com os mostradores que você escolher usar. Nenhum outro dado é compartilhado.
```

### ES

```text
Water Reminder es 100 % sin conexión. Nunca se conecta al teléfono ni a internet, no tiene cuenta ni anuncios, y ningún dato sale del reloj. Todos los datos (agua registrada, meta, rachas, historial y ajustes) se guardan solo en el reloj.

Permisos y para qué los usa la app:
• Background (segundo plano): permite que los recordatorios y la pregunta después del entrenamiento funcionen con la app cerrada.
• Notificaciones: muestra los recordatorios, el resumen de la noche y la pregunta después del entrenamiento.
• Perfil de usuario: lee solo el inicio y la duración de los entrenamientos (para la meta dinámica y la pregunta después del entrenamiento) y el horario de sueño configurado en el reloj (para silenciar los recordatorios mientras duermes). El horario de sueño nunca se guarda ni se muestra. De los entrenamientos, la app guarda en el reloj solo la hora de inicio del último entrenamiento ya contado, para no contarlo dos veces. Ningún dato del perfil se muestra ni sale del reloj.
• Publicación de complicaciones: comparte solo el progreso del día (%) con las esferas que elijas usar. No se comparte ningún otro dato.
```

---

## 5. Novidades da versão 1.0.0 ("What's new")

### EN

```text
First public release.
• One-press logging: hold START or touch and hold the screen to add your bottle, with undo
• Smart reminders: pace mode, silent during workouts, Do Not Disturb and sleep
• Evening summary and post-workout question
• Goal by weight, manual or smart (more water on workout days)
• Achievements: streaks, milestones, stats, 7-day chart and 30-day calendar
• Glance, watch face complication, ml/oz, buttons and touch
• English, Portuguese and Spanish. 100% offline
```

### PT

```text
Primeira versão pública.
• Registro em um gesto: segure START ou toque e segure a tela para adicionar sua garrafa, com desfazer
• Lembretes inteligentes: por ritmo, em silêncio no treino, no "Não perturbe" e no sono
• Resumo da noite e pergunta pós-treino
• Meta pelo peso, manual ou dinâmica (mais água nos dias de treino)
• Conquistas: sequências, medalhas, estatísticas, gráfico de 7 dias e calendário de 30 dias
• Resumo (glance), complicação de mostrador, ml/oz, botões e toque
• Português, inglês e espanhol. 100% offline
```

### ES

```text
Primera versión pública.
• Registro en un gesto: mantén pulsado START o la pantalla para añadir tu botella, con opción de deshacer
• Recordatorios inteligentes: por ritmo, en silencio durante el entrenamiento, en "No molestar" y al dormir
• Resumen de la noche y pregunta después del entrenamiento
• Meta según tu peso, manual o dinámica (más agua los días de entrenamiento)
• Logros: rachas, medallas, estadísticas, gráfico de 7 días y calendario de 30 días
• Vistazo (glance), complicación para esferas, ml/oz, botones y pantalla táctil
• Español, inglés y portugués. 100 % sin conexión
```

---

## 6. Palavras-chave / tags sugeridas

| Idioma | Palavras-chave |
|---|---|
| EN | water reminder, hydration, drink water, water tracker, water intake, offline, privacy, no phone, streak, pace, workout, Forerunner, vivoactive |
| PT | lembrete de água, hidratação, beber água, controle de água, sem celular, offline, privacidade, sequência, metas, ritmo, treino, Forerunner, vivoactive |
| ES | recordatorio de agua, hidratación, beber agua, control de agua, sin teléfono, sin conexión, privacidad, racha, metas, ritmo, entrenamiento, Forerunner, vivoactive |

Categoria sugerida na loja: Saúde e fitness (Health & Fitness).
