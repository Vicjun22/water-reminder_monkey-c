# Página da loja (Connect IQ Store), versão 1.0.0

Autor: agente `localization`. Data: 2026-12-09.
Fontes: CLAUDE.md, README.md, CHANGELOG.md (0.4.2 a 0.6.0), `docs/market/2026-12-09-hidratacao.md`, `manifest.xml` e os `strings.xml` dos 3 idiomas.

Como usar este arquivo:
- Cada campo está em um bloco de texto pronto para copiar e colar no Developer Dashboard. A loja não interpreta markdown: os blocos usam só parágrafos, títulos em maiúsculas e listas com "•".
- Inglês é o idioma principal da página; português (Brasil), espanhol (neutro), alemão, francês e italiano entram como traduções. As seções DE/FR/IT foram traduzidas do texto em inglês (2026-12-09).
- Os nomes de telas e ajustes citados são os mesmos que aparecem no app em cada idioma (ex.: EN "Smart goal" / PT e ES "Meta dinâmica"; EN "Streak" / PT "Sequência" / ES "Racha").
- Nenhum concorrente é citado. Só aparecem funcionalidades que existem na versão atual.

## Observações para revisão (antes de publicar)

1. **UserProfile, "nada é gravado"**: o horário de sono de fato não é gravado nem exibido. Do histórico de atividades, porém, o app grava no relógio o **início do último treino já contado** (`K_SMART_LAST`, em `Store.mc`), para não somar o mesmo treino duas vezes na meta dinâmica. Por isso os textos abaixo dizem que "nenhum dado do perfil é exibido nem sai do relógio" e que o app "guarda no relógio só o horário de início do último treino já contado". O README (seção Privacidade) ainda diz "nada é gravado nem exibido"; vale ajustar lá também (não alterei, fora do escopo).
2. **Segurar START nos vívoactive**: segurar o botão de cima ainda não foi validado no relógio real (CLAUDE.md). O texto diz "segure START (ou toque e segure a tela)"; o toque longo cobre os vívoactive de qualquer jeito.
3. **Complicação**: escrita como "para mostradores compatíveis, como o Face It e mostradores Connect IQ que aceitam complicações". Não prometemos os mostradores nativos da Garmin.
4. **Forerunner 265 Music**: o README diz que usa o mesmo ID do FR265; o CLAUDE.md diz que não existe no SDK. A lista de aparelhos abaixo segue o pedido (5 aparelhos). A própria loja mostra a lista oficial a partir do manifest.
5. **Termos de sistema**: PT "Não perturbe", ES "No molestar" (nomes usados nos relógios Garmin). Glance: PT "resumo (glance)", ES "vistazo (glance)". Mostrador: ES "esfera", como no Garmin em espanhol. DE: "Nicht stören", "Übersicht (Glance)", "Zifferblatt". FR: "Ne pas déranger", "résumé (glance)", "cadran". IT: "Non disturbare", "riepilogo (glance)", "quadrante". O nome Garmin de glance em DE/FR/IT deve ser confirmado num relógio nesses idiomas; por isso aparece sempre "(Glance)" ao lado.
6. **Idiomas nas seções EN/PT/ES**: a descrição completa e as novidades em EN, PT e ES ainda dizem "inglês, português e espanhol". Quando o `manifest.xml` ganhar `deu`, `fre` e `ita`, essas linhas precisam listar os seis idiomas. As seções DE/FR/IT já listam os seis. Não alterei as seções existentes.
7. **Tratamento**: DE usa "du" (tom atual das lojas e do marketing Garmin em alemão); FR usa "vous" (como a Garmin em francês); IT usa "tu" (como os manuais Garmin em italiano: "premi", "tieni premuto").
8. **Forerunner 255s**: é o novo pior caso de tela, mas não está na lista de aparelhos abaixo porque o manifest ainda não o inclui. Quando entrar, acrescentar nos 6 idiomas (e "Forerunner 255s Music", se também entrar).

---

## 1. Nome

| Idioma | Nome |
|---|---|
| EN | Water Reminder |
| PT | Water Reminder |
| ES | Water Reminder |
| DE | Water Reminder |
| FR | Water Reminder |
| IT | Water Reminder |

---

## 2. Descrição curta (≤ 80 caracteres)

| Idioma | Texto | Caracteres |
|---|---|---|
| EN | Smart water reminders and fast logging. 100% offline, no phone needed. | 70 |
| PT | Lembretes inteligentes e registro rápido de água. Sem internet, sem celular. | 76 |
| ES | Recordatorios inteligentes y registro rápido de agua. Sin internet ni teléfono. | 79 |
| DE | Clevere Trinkerinnerungen und schnelles Erfassen. 100 % offline, ohne Handy. | 76 |
| FR | Rappels intelligents pour boire et saisie rapide. Sans internet ni téléphone. | 77 |
| IT | Promemoria intelligenti per bere, registro rapido. Senza internet né telefono. | 78 |

Caso crítico: ES está a 1 caractere do limite. Alternativa mais curta, se o campo contar diferente: "Recordatorios inteligentes y registro rápido de agua. Sin internet." (67).
DE/FR/IT também ficaram perto do limite. Alternativas mais curtas: DE "Clevere Trinkerinnerungen und schnelles Erfassen. Ohne Handy." (61); FR "Rappels intelligents pour boire et saisie rapide. Sans internet." (64); IT "Promemoria intelligenti per bere, registro rapido. 100% offline." (64). DE usa "100 %" com espaço (norma Duden); IT "100%" sem espaço (uso comum em italiano).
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
Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive, Approach (65 models; full list on this page)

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
Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive, Approach (65 modelos; lista completa nesta página)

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
Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive, Approach (65 modelos; lista completa en esta página)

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

### DE

```text
Water Reminder hilft dir, jeden Tag genug Wasser zu trinken, direkt am Handgelenk. Erfasse ein Getränk mit einem Tastendruck, erhalte Erinnerungen nur dann, wenn du sie brauchst, und baue eine Serie von Tagen mit erreichtem Ziel auf.

Alles läuft auf der Uhr: kein Handy, kein Internet, kein Konto. Keine Daten verlassen deine Uhr.

SCHNELL ERFASSEN
• Halte START 1,5 Sekunden gedrückt (oder berühre und halte den Bildschirm), um deine Lieblingsflasche hinzuzufügen
• Oder öffne Trinken und wähle deine Flasche, eine Schnellmenge oder eine eigene Menge
• Versehentlich erfasst? Mach den Eintrag direkt danach rückgängig oder bis zu 5 Einträge des Tages über das Menü
• Hauptbildschirm mit der heutigen Menge, deinem Ziel, einem Fortschrittsring und deinem echten Prozentwert, auch über 100 %

INTELLIGENTE ERINNERUNGEN
• Erinnerungen funktionieren auch bei geschlossener App: stündlich von 8 bis 22 Uhr oder mit eigenem Beginn, Ende und Intervall (30 Min. bis 3 Std.)
• Nach Plan (standardmäßig aktiviert): Du wirst nur erinnert, wenn du hinter dem erwarteten Tagesverlauf liegst
• Stumm während des Trainings, bei „Nicht stören“, in deiner Schlafenszeit, nach Erreichen des Ziels und direkt nach einem Eintrag
• Erfasse deine Flasche direkt aus der Erinnerung mit der Taste „+“
• Abendübersicht 1 Stunde vor Ende der Erinnerungen: wie viel noch bis zum Ziel fehlt oder dass ein neuer Serienrekord in Reichweite ist. Höchstens einmal am Tag und nur, wenn das Ziel noch nicht erreicht ist

ZIELE, DIE SICH DEINEM TRAINING ANPASSEN
• Tagesziel nach Gewicht (35 ml pro kg) oder manuell
• Auto-Ziel (optional): plus 500 ml pro Trainingsstunde, bis zu 1.500 ml pro Tag
• Nach dem Training fragt eine Benachrichtigung, ob du dabei getrunken hast, mit einer Taste zum Erfassen deiner Flasche

ERFOLGE
• Aktuelle und beste Serie, mit Hinweis, wenn dein Rekord nah ist
• Diagramm der letzten 7 Tage mit Ziellinie und ein 30-Tage-Kalender
• Medaillen: Serien von 7, 30, 100 und 365 Tagen und 100 L Wasser
• Statistiken: Durchschnitt der letzten 7 Tage, Gesamtmenge, Tage mit erreichtem Ziel in den letzten 30 Tagen und dein bester Tag
• Animation und Vibration, wenn du dein Ziel oder einen neuen Rekord erreichst (plus Töne auf der Forerunner)

IMMER IM BLICK
• Übersicht (Glance) mit dem heutigen Stand, deinem Plan-Status und der Uhrzeit der nächsten Erinnerung
• Plan-Markierung auf dem Ring und in der Übersicht: wo du jetzt stehen solltest
• Komplikation mit dem heutigen Fortschritt (%) für kompatible Zifferblätter, z. B. Face It und Connect IQ-Zifferblätter, die Komplikationen unterstützen

FÜR DEINE UHR GEMACHT
• Volle Bedienung mit Tasten und per Touch: Auf der Forerunner 255 funktioniert alles mit den Tasten
• ml/kg oder oz/lb: automatisch (wie die Uhr), metrisch oder imperial
• Deutsch, Englisch, Französisch, Italienisch, Portugiesisch und Spanisch, je nach Sprache der Uhr
• Der Tag wechselt von selbst, auch wenn die App um Mitternacht geöffnet ist
• Deine Daten bleiben bei App-Updates erhalten

KOMPATIBLE GERÄTE
Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive, Approach (65 Modelle; vollständige Liste auf dieser Seite)

SO GEHT'S
1. Öffne Water Reminder über die Übersicht (Glance) oder die App-Liste.
2. Drücke START (oder tippe auf die Bildschirmmitte), um Wasser hinzuzufügen.
3. Drücke DOWN, wische nach oben oder tippe auf „Mehr“, um die Optionen zu öffnen: Ziel, Erfolge und Einstellungen.

DATENSCHUTZ
Water Reminder ist zu 100 % offline. Die App verbindet sich nie mit dem Handy oder dem Internet, und keine Daten verlassen deine Uhr. Die App fordert keine Kommunikationsberechtigung an: Du kannst das in der Liste der Berechtigungen auf dieser Seite prüfen.
• Hintergrund (Background): Erinnerungen bei geschlossener App
• Benachrichtigungen: zeigt die Erinnerungen an
• Benutzerprofil: liest nur Startzeit und Dauer deiner Trainings (Auto-Ziel und Frage nach dem Training) und deine Schlafenszeit (damit die Erinnerungen stumm bleiben). Nichts wird angezeigt und nichts verlässt die Uhr
• Komplikationen veröffentlichen: teilt nur den heutigen Fortschritt (%) mit den Zifferblättern, die du auswählst
```

### FR

```text
Water Reminder vous aide à boire assez d'eau chaque jour, directement depuis votre poignet. Enregistrez une boisson d'une seule pression, recevez des rappels uniquement quand vous en avez besoin et construisez une série de jours avec votre objectif atteint.

Tout fonctionne sur la montre : pas de téléphone, pas d'internet, pas de compte. Aucune donnée ne quitte votre montre.

SAISIE RAPIDE
• Maintenez START 1,5 seconde (ou maintenez le doigt sur l'écran) pour ajouter votre gourde favorite
• Ou ouvrez Ajout d'eau et choisissez votre gourde, une quantité rapide ou une quantité personnalisée
• Une erreur ? Annulez juste après l'enregistrement, ou annulez jusqu'à 5 entrées du jour depuis le menu
• Écran principal avec le total du jour, votre objectif, un anneau de progression et votre pourcentage réel, même au-delà de 100 %

RAPPELS INTELLIGENTS
• Les rappels fonctionnent même app fermée : toutes les heures de 8 h à 22 h, ou avec le début, la fin et l'intervalle de votre choix (de 30 min à 3 h)
• Rythme (activé par défaut) : vous n'êtes rappelé que si vous êtes en retard sur le rythme prévu de la journée
• Silencieux pendant l'entraînement, en mode « Ne pas déranger », pendant vos heures de sommeil, une fois l'objectif atteint et juste après un enregistrement
• Enregistrez votre gourde directement depuis le rappel avec le bouton « + »
• Résumé du soir, 1 heure avant la fin des rappels : ce qu'il reste pour atteindre votre objectif, ou qu'un nouveau record de série est à portée. Au maximum une fois par jour, et seulement si l'objectif n'est pas encore atteint

DES OBJECTIFS QUI SUIVENT VOTRE ENTRAÎNEMENT
• Objectif quotidien selon le poids (35 ml par kg) ou manuel
• Objectif auto (facultatif) : ajoute 500 ml par heure d'entraînement, jusqu'à 1 500 ml par jour
• Après un entraînement, une notification vous demande si vous avez bu pendant l'effort, avec un bouton pour enregistrer votre gourde

RÉUSSITES
• Série actuelle et meilleure série, avec un signal quand votre record est proche
• Graphique des 7 derniers jours avec la ligne d'objectif, et calendrier de 30 jours
• Médailles : séries de 7, 30, 100 et 365 jours, et 100 L d'eau
• Statistiques : moyenne sur 7 jours, total bu, jours avec objectif atteint sur les 30 derniers jours et votre meilleur jour
• Animation et vibration quand vous atteignez votre objectif ou un nouveau record (et sons sur les Forerunner)

TOUJOURS EN VUE
• Résumé (glance) avec le bilan du jour, votre rythme et l'heure du prochain rappel
• Repère de rythme sur l'anneau et dans le résumé : où vous devriez en être maintenant
• Complication avec la progression du jour (%) pour les cadrans compatibles, comme Face It et les cadrans Connect IQ qui acceptent les complications

CONÇU POUR VOTRE MONTRE
• Contrôle complet avec les boutons et l'écran tactile : sur la Forerunner 255, tout fonctionne avec les boutons
• ml/kg ou oz/lb : automatique (selon la montre), métrique ou impérial
• Français, anglais, allemand, italien, portugais et espagnol, selon la langue de la montre
• Le jour change tout seul, même avec l'app ouverte à minuit
• Vos données sont conservées lors des mises à jour de l'app

APPAREILS COMPATIBLES
Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive, Approach (65 modèles ; liste complète sur cette page)

UTILISATION
1. Ouvrez Water Reminder depuis le résumé (glance) ou la liste des applications.
2. Appuyez sur START (ou touchez le centre de l'écran) pour ajouter de l'eau.
3. Appuyez sur DOWN, balayez vers le haut ou touchez « Plus » pour ouvrir les Options : objectif, réussites et paramètres.

CONFIDENTIALITÉ
Water Reminder est 100 % hors ligne. L'app ne se connecte jamais au téléphone ni à internet, et aucune donnée ne quitte votre montre. Elle ne demande pas l'autorisation de communication : vous pouvez le vérifier dans la liste des autorisations de cette page.
• Arrière-plan (Background) : rappels avec l'app fermée
• Notifications : afficher les rappels
• Profil utilisateur : lit uniquement l'heure de début et la durée de vos entraînements (objectif auto et question après l'entraînement) et vos heures de sommeil (pour garder les rappels silencieux). Rien n'est affiché et rien ne quitte la montre
• Publication de complications : partage uniquement la progression du jour (%) avec les cadrans que vous choisissez
```

### IT

```text
Water Reminder ti aiuta a bere abbastanza acqua ogni giorno, direttamente dal polso. Registra un bicchiere con una sola pressione, ricevi promemoria solo quando servono e costruisci una serie di giorni con l'obiettivo raggiunto.

Tutto funziona sull'orologio: niente telefono, niente internet, nessun account. Nessun dato lascia l'orologio.

REGISTRAZIONE RAPIDA
• Tieni premuto START per 1,5 secondi (o tieni il dito sullo schermo) per aggiungere la tua borraccia preferita
• Oppure apri Bere acqua e scegli la borraccia, una quantità rapida o una quantità personalizzata
• Registrato per errore? Annulla subito dopo, oppure annulla fino a 5 registrazioni del giorno dal menu
• Schermata principale con il totale di oggi, l'obiettivo, un anello di avanzamento e la percentuale reale, anche oltre il 100%

PROMEMORIA INTELLIGENTI
• I promemoria funzionano anche con l'app chiusa: ogni ora dalle 8 alle 22, oppure con inizio, fine e intervallo scelti da te (da 30 min a 3 h)
• Ritmo (attivo per impostazione predefinita): ricevi un promemoria solo se sei indietro rispetto al ritmo previsto per la giornata
• Silenziosi durante l'allenamento, in "Non disturbare", nelle ore di sonno, dopo aver raggiunto l'obiettivo e subito dopo una registrazione
• Registra la borraccia direttamente dal promemoria con il pulsante "+"
• Riepilogo serale, 1 ora prima della fine dei promemoria: quanto manca all'obiettivo, oppure che un nuovo record di serie è a portata di mano. Al massimo una volta al giorno, e solo se l'obiettivo non è ancora raggiunto

OBIETTIVI CHE SEGUONO IL TUO ALLENAMENTO
• Obiettivo giornaliero in base al peso (35 ml per kg) o manuale
• Obiettivo auto (facoltativo): aggiunge 500 ml per ogni ora di allenamento, fino a 1.500 ml al giorno
• Dopo un allenamento, una notifica ti chiede se hai bevuto durante l'attività, con un pulsante per registrare la borraccia

TRAGUARDI
• Serie attuale e serie migliore, con un avviso quando il record è vicino
• Grafico degli ultimi 7 giorni con la linea dell'obiettivo e calendario di 30 giorni
• Medaglie: serie di 7, 30, 100 e 365 giorni e 100 L d'acqua
• Statistiche: media degli ultimi 7 giorni, totale bevuto, giorni con obiettivo raggiunto negli ultimi 30 giorni e il tuo giorno migliore
• Animazione e vibrazione quando raggiungi l'obiettivo o un nuovo record (e suoni sui Forerunner)

SEMPRE IN VISTA
• Riepilogo (glance) con il resoconto di oggi, il tuo ritmo e l'ora del prossimo promemoria
• Indicatore di ritmo sull'anello e nel riepilogo: dove dovresti essere adesso
• Complicazione con l'avanzamento del giorno (%) per i quadranti compatibili, come Face It e i quadranti Connect IQ che supportano le complicazioni

FATTO PER IL TUO OROLOGIO
• Controllo completo con i tasti e con il touchscreen: sul Forerunner 255 tutto funziona con i tasti
• ml/kg o oz/lb: automatico (come l'orologio), metrico o imperiale
• Italiano, inglese, francese, tedesco, portoghese e spagnolo, in base alla lingua dell'orologio
• Il giorno cambia da solo, anche con l'app aperta a mezzanotte
• I tuoi dati restano anche dopo gli aggiornamenti dell'app

DISPOSITIVI COMPATIBILI
Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive, Approach (65 modelli; elenco completo in questa pagina)

COME SI USA
1. Apri Water Reminder dal riepilogo (glance) o dall'elenco delle app.
2. Premi START (o tocca il centro dello schermo) per aggiungere acqua.
3. Premi DOWN, scorri verso l'alto o tocca "Altro" per aprire Opzioni: obiettivo, traguardi e impostazioni.

PRIVACY
Water Reminder è 100% offline. Non si collega mai al telefono né a internet, e nessun dato lascia l'orologio. L'app non richiede l'autorizzazione di comunicazione: puoi verificarlo nell'elenco delle autorizzazioni di questa pagina.
• Background (in secondo piano): promemoria con l'app chiusa
• Notifiche: mostrare i promemoria
• Profilo utente: legge solo l'ora di inizio e la durata degli allenamenti (obiettivo auto e domanda dopo l'allenamento) e le ore di sonno (per tenere silenziosi i promemoria). Nulla viene mostrato e nulla lascia l'orologio
• Pubblicazione di complicazioni: condivide solo l'avanzamento del giorno (%) con i quadranti che scegli
```

Notas de formato:
- Números: EN "1,500 ml", "1.5 seconds"; PT "1.500 ml", "1,5 segundo"; ES "1500 ml" (norma RAE: sem separador em 4 dígitos), "1,5 segundos", "100 %" com espaço.
- Horários: EN "8 AM to 10 PM"; PT "8h às 22h"; ES "8:00 a 22:00".
- "Logged by mistake?" / "Registrou sem querer?" / "¿Te equivocaste?" se referem ao desfazer (até 5 registros do dia).
- DE: "1.500 ml", "1,5 Sekunden", "100 %" com espaço, "8 bis 22 Uhr", aspas „…“. FR: "1 500 ml", "1,5 seconde" (singular abaixo de 2), "100 %", "8 h à 22 h", aspas « … ». Os espaços antes de : ? « » estão como espaço comum nos blocos; se o campo da loja aceitar, trocar por espaço não separável (U+00A0) para não quebrar linha antes da pontuação. IT: "1.500 ml", "1,5 secondi", "100%", "dalle 8 alle 22".
- Os nomes de telas e ajustes nas seções DE/FR/IT são os mesmos dos `strings.xml`: DE "Trinken", "Auto-Ziel", "Nach Plan", "Erfolge", "Mehr"; FR "Ajout d'eau", "Objectif auto", "Rythme", "Réussites", "Plus"; IT "Bere acqua", "Obiettivo auto", "Ritmo", "Traguardi", "Altro".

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

### DE

```text
Water Reminder ist zu 100 % offline. Die App verbindet sich nie mit dem Handy oder dem Internet, hat kein Konto und keine Werbung, und keine Daten verlassen deine Uhr. Alle Daten (erfasstes Wasser, Ziel, Serien, Verlauf und Einstellungen) werden nur auf der Uhr gespeichert.

Berechtigungen und wofür die App sie nutzt:
• Hintergrund (Background): damit Erinnerungen und die Frage nach dem Training auch bei geschlossener App funktionieren.
• Benachrichtigungen: zeigt die Erinnerungen, die Abendübersicht und die Frage nach dem Training an.
• Benutzerprofil: liest nur Startzeit und Dauer deiner Trainings (für das Auto-Ziel und die Frage nach dem Training) und die auf der Uhr eingestellte Schlafenszeit (damit die Erinnerungen stumm bleiben, während du schläfst). Die Schlafenszeit wird nie gespeichert oder angezeigt. Von den Trainings speichert die App auf der Uhr nur die Startzeit des zuletzt gezählten Trainings, damit es nicht doppelt gezählt wird. Nichts aus deinem Profil wird angezeigt oder verlässt die Uhr.
• Komplikationen veröffentlichen: teilt nur den heutigen Fortschritt (%) mit den Zifferblättern, die du verwendest. Keine anderen Daten werden geteilt.
```

### FR

```text
Water Reminder est 100 % hors ligne. L'app ne se connecte jamais au téléphone ni à internet, n'a ni compte ni publicité, et aucune donnée ne quitte votre montre. Toutes les données (eau enregistrée, objectif, séries, historique et paramètres) sont stockées uniquement sur la montre.

Autorisations et leur utilisation :
• Arrière-plan (Background) : permet aux rappels et à la question après l'entraînement de fonctionner app fermée.
• Notifications : affiche les rappels, le résumé du soir et la question après l'entraînement.
• Profil utilisateur : lit uniquement l'heure de début et la durée de vos entraînements (pour l'objectif auto et la question après l'entraînement) et les heures de sommeil réglées sur la montre (pour garder les rappels silencieux pendant que vous dormez). Vos heures de sommeil ne sont jamais enregistrées ni affichées. Des entraînements, l'app conserve sur la montre uniquement l'heure de début du dernier entraînement déjà compté, pour ne pas le compter deux fois. Aucune donnée du profil n'est affichée ni ne quitte la montre.
• Publication de complications : partage uniquement la progression du jour (%) avec les cadrans que vous choisissez d'utiliser. Aucune autre donnée n'est partagée.
```

### IT

```text
Water Reminder è 100% offline. Non si collega mai al telefono né a internet, non ha account né pubblicità, e nessun dato lascia l'orologio. Tutti i dati (acqua registrata, obiettivo, serie, cronologia e impostazioni) sono salvati solo sull'orologio.

Autorizzazioni e a cosa servono:
• Background (in secondo piano): permette ai promemoria e alla domanda dopo l'allenamento di funzionare con l'app chiusa.
• Notifiche: mostra i promemoria, il riepilogo serale e la domanda dopo l'allenamento.
• Profilo utente: legge solo l'ora di inizio e la durata degli allenamenti (per l'obiettivo auto e la domanda dopo l'allenamento) e le ore di sonno impostate sull'orologio (per tenere silenziosi i promemoria mentre dormi). Le ore di sonno non vengono mai salvate né mostrate. Degli allenamenti, l'app conserva sull'orologio solo l'ora di inizio dell'ultimo allenamento già conteggiato, per non contarlo due volte. Nessun dato del profilo viene mostrato o lascia l'orologio.
• Pubblicazione di complicazioni: condivide solo l'avanzamento del giorno (%) con i quadranti che scegli di usare. Nessun altro dato viene condiviso.
```

---

## 5. Novidades da versão 1.1.0 ("What's new")

### EN

```text
• 65 Garmin watches: Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive and Approach
• German, French and Italian
• Today list: every drink with its time; delete any entry
• Settings > Amounts: choose up to 6 amounts for the Add water menu. New defaults: 200, 250, 300, 500, 750 and 1000 ml (100 and 150 ml can be added back in Amounts)
• Reminders: active days and "Pause today"
• Second notification button with a smaller amount (e.g. +250 ml)
• Glance title never cut off
```

### PT

```text
• 65 relógios Garmin: Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive e Approach
• Alemão, francês e italiano
• Lista Hoje: cada registro com a hora; apague qualquer um
• Ajustes > Quantidades: escolha até 6 quantidades do menu Beber água. Novo padrão: 200, 250, 300, 500, 750 e 1000 ml (100 e 150 ml podem voltar em Quantidades)
• Lembretes: dias ativos e "Pausar hoje"
• Segundo botão na notificação com uma quantidade menor (ex.: +250 ml)
• Título do glance nunca cortado
```

### ES

```text
• 65 relojes Garmin: Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive y Approach
• Alemán, francés e italiano
• Lista Hoy: cada registro con su hora; borra el que quieras
• Ajustes > Cantidades: elige hasta 6 cantidades del menú Añadir agua. Nuevos valores: 200, 250, 300, 500, 750 y 1000 ml (100 y 150 ml se pueden volver a añadir en Cantidades)
• Recordatorios: días activos y "Pausar hoy"
• Segundo botón en la notificación con una cantidad menor (p. ej., +250 ml)
• El título del vistazo ya no se corta
```

### DE

```text
• 65 Garmin-Uhren: Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive und Approach
• Deutsch, Französisch und Italienisch
• Liste „Heute“: jeder Eintrag mit Uhrzeit; beliebige Einträge löschen
• Einstellungen > Mengen: bis zu 6 Mengen für das Menü „Trinken“. Neue Standardwerte: 200, 250, 300, 500, 750 und 1000 ml (100 und 150 ml lassen sich unter „Mengen“ wieder hinzufügen)
• Erinnerungen: aktive Tage und „Heute Pause“
• Zweite Taste in der Benachrichtigung mit einer kleineren Menge (z. B. +250 ml)
• Glance-Titel wird nie abgeschnitten
```

### FR

```text
• 65 montres Garmin : Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive et Approach
• Allemand, français et italien
• Liste Aujourd'hui : chaque prise avec son heure ; supprimez celle que vous voulez
• Paramètres > Quantités : jusqu'à 6 quantités pour le menu Ajout d'eau. Nouvelles valeurs par défaut : 200, 250, 300, 500, 750 et 1000 ml (100 et 150 ml peuvent être rajoutés dans Quantités)
• Rappels : jours actifs et « Pause du jour »
• Second bouton dans la notification avec une quantité plus petite (ex. : +250 ml)
• Le titre du glance n'est plus coupé
```

### IT

```text
• 65 orologi Garmin: Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive e Approach
• Tedesco, francese e italiano
• Elenco Oggi: ogni registrazione con l'ora; elimina quella che vuoi
• Impostazioni > Quantità: fino a 6 quantità per il menu Bere acqua. Nuovi valori predefiniti: 200, 250, 300, 500, 750 e 1000 ml (100 e 150 ml si possono riaggiungere in Quantità)
• Promemoria: giorni e "Pausa oggi"
• Secondo pulsante nella notifica con una quantità minore (es. +250 ml)
• Il titolo del glance non viene più tagliato
```

---

## 5b. Novidades da versão 1.0.0 (histórico)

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

### DE

```text
Erste öffentliche Version.
• Erfassen mit einer Geste: START gedrückt halten oder den Bildschirm berühren und halten, um deine Flasche hinzuzufügen, mit Rückgängig
• Intelligente Erinnerungen: Nach Plan, stumm beim Training, bei „Nicht stören“ und im Schlaf
• Abendübersicht und Frage nach dem Training
• Ziel nach Gewicht, manuell oder automatisch (mehr Wasser an Trainingstagen)
• Erfolge: Serien, Medaillen, Statistiken, 7-Tage-Diagramm und 30-Tage-Kalender
• Übersicht (Glance), Zifferblatt-Komplikation, ml/oz, Tasten und Touch
• Deutsch, Englisch, Französisch, Italienisch, Portugiesisch und Spanisch. 100 % offline
```

### FR

```text
Première version publique.
• Enregistrement en un geste : maintenez START ou le doigt sur l'écran pour ajouter votre gourde, avec annulation
• Rappels intelligents : selon le rythme, silencieux pendant l'entraînement, en « Ne pas déranger » et pendant le sommeil
• Résumé du soir et question après l'entraînement
• Objectif selon le poids, manuel ou auto (plus d'eau les jours d'entraînement)
• Réussites : séries, médailles, statistiques, graphique sur 7 jours et calendrier de 30 jours
• Résumé (glance), complication pour cadran, ml/oz, boutons et écran tactile
• Français, anglais, allemand, italien, portugais et espagnol. 100 % hors ligne
```

### IT

```text
Prima versione pubblica.
• Registrazione con un gesto: tieni premuto START o il dito sullo schermo per aggiungere la borraccia, con annullamento
• Promemoria intelligenti: in base al ritmo, silenziosi durante l'allenamento, in "Non disturbare" e nel sonno
• Riepilogo serale e domanda dopo l'allenamento
• Obiettivo dal peso, manuale o automatico (più acqua nei giorni di allenamento)
• Traguardi: serie, medaglie, statistiche, grafico di 7 giorni e calendario di 30 giorni
• Riepilogo (glance), complicazione per quadrante, ml/oz, tasti e touchscreen
• Italiano, inglese, francese, tedesco, portoghese e spagnolo. 100% offline
```

---

## 6. Palavras-chave / tags sugeridas

| Idioma | Palavras-chave |
|---|---|
| EN | water reminder, hydration, drink water, water tracker, water intake, offline, privacy, no phone, streak, pace, workout, Forerunner, vivoactive |
| PT | lembrete de água, hidratação, beber água, controle de água, sem celular, offline, privacidade, sequência, metas, ritmo, treino, Forerunner, vivoactive |
| ES | recordatorio de agua, hidratación, beber agua, control de agua, sin teléfono, sin conexión, privacidad, racha, metas, ritmo, entrenamiento, Forerunner, vivoactive |
| DE | Trinkerinnerung, Wasser trinken, Flüssigkeitszufuhr, Trinkmenge, Hydration, offline, Datenschutz, ohne Handy, Serie, Ziel, Training, Forerunner, vivoactive |
| FR | rappel d'eau, hydratation, boire de l'eau, suivi d'hydratation, hors ligne, confidentialité, sans téléphone, série, objectif, rythme, entraînement, Forerunner, vivoactive |
| IT | promemoria acqua, idratazione, bere acqua, monitoraggio acqua, offline, privacy, senza telefono, serie, obiettivo, ritmo, allenamento, Forerunner, vivoactive |

Categoria sugerida na loja: Saúde e fitness (Health & Fitness).
