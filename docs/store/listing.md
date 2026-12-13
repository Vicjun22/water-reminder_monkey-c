# Página da loja (Connect IQ Store), versão 1.3.1

Autor: agente `localization`. Data: 2026-12-09; seção 1.2.0 em 2026-12-10; seção 1.3.0 em 2026-12-13.

**Versão 1.3.0 (2026-12-13):** nova pergunta na FAQ da descrição ("Liguei 'Só no pulso' e não recebo lembretes?": FC no pulso desligada; relógio fora do pulso/parado; carregando), com o nome do ajuste igual ao do app em cada idioma (`NotifWrist`). Para manter ≤ 3950 sem medir de novo o texto inteiro, cada idioma foi ajustado por **diferença contada** (FAQ nova menos cortes, quebra de linha = 1), sobre os tamanhos medidos na 1.2.0: EN +163 (sem cortes) → ≤ 3762; PT +150 − 17 ("água durante ele" no pós-treino) → ≤ 3932; ES +131 − 139 → ≤ 3941; DE +131 − 119 → ≤ 3936; FR +144 − 117 → ≤ 3938; IT +143 − 111 → ≤ 3936. Cortes em ES/DE/FR/IT: linha "Tus datos se conservan…" e equivalentes (fica em EN/PT; é a regra permanente, mas o argumento mais fraco da descrição), "direto/directamente/direkt/directement/direttamente" no lembrete, "para cada um" nos sons (DE/FR/IT), resposta da FAQ de som encurtada (ES/DE/FR/IT) e trechos redundantes (ES: "durante él", controle por toque, permissão; DE: "auch", "aktiviert"→"an", toque longo; FR/IT: toque longo; IT: "ogni"). Recontar com ferramenta antes de colar, por segurança. Novidades da 1.3.0 na seção 5.

**Versão 1.2.0 (2026-12-10):** a descrição completa (seção 3) passou a ser a da 1.2.0, com os argumentos nas primeiras linhas (não acorda de madrugada, calado no treino, não lembra logo após registrar), FAQ curta ("Por que não recebi lembrete?", "Por que o aviso não tem som?", "Como trocar ml/oz?"), sons escolhidos por evento em todos os relógios menos vívoactive (substitui "sons só nos Forerunner") e linha final pedindo avaliação, sem incentivo (`docs/market/2026-12-10-top1.md`, B2/B3/B6). Para caber em 4000, saíram da descrição: o item "Silencioso durante treinos…" (coberto pelas primeiras linhas e pela FAQ), "Tela principal…", "O dia vira sozinho…", o item ml/oz (coberto pela FAQ) e "lista completa nesta página"; resumo da noite, complicação e privacidade ficaram mais curtos. Tamanhos medidos (caracteres, quebras de linha contadas como 1): EN 3575–3599, PT 3775–3799, ES 3937–3949, DE 3918–3924, FR 3905–3911, IT 3900–3904 (todas ≤ 3950). A descrição da 1.1.0 está no histórico do git (commit `fa222a5`). Novidades da 1.2.0 na seção 5.
Fontes: CLAUDE.md, README.md, CHANGELOG.md (0.4.2 a 0.6.0), `docs/market/2026-12-09-hidratacao.md`, `manifest.xml` e os `strings.xml` dos 3 idiomas.

Como usar este arquivo:
- Cada campo está em um bloco de texto pronto para copiar e colar no Developer Dashboard. A loja não interpreta markdown: os blocos usam só parágrafos, títulos em maiúsculas e listas com "•". O campo "What's new" recusa o caractere ">" (e, por segurança, "<" e setas): para caminhos de menu, use "Quantidades (em Ajustes)". A descrição completa aceita no máximo 4000 caracteres: na 1.2.0 vai de ~3590 (EN) a ~3945 (ES); ao acrescentar texto, recontar (ES, DE, FR e IT ficam todos perto de 3900–3950).
- Inglês é o idioma principal da página; português (Brasil), espanhol (neutro), alemão, francês e italiano entram como traduções. As seções DE/FR/IT foram traduzidas do texto em inglês (2026-12-09).
- Os nomes de telas e ajustes citados são os mesmos que aparecem no app em cada idioma (ex.: EN "Smart goal" / PT e ES "Meta dinâmica"; EN "Streak" / PT "Sequência" / ES "Racha").
- Nenhum concorrente é citado. Só aparecem funcionalidades que existem na versão atual.

## Observações para revisão (antes de publicar)

1. **UserProfile, "nada é gravado"**: o horário de sono de fato não é gravado nem exibido. Do histórico de atividades, porém, o app grava no relógio o **início do último treino já contado** (`K_SMART_LAST`, em `Store.mc`), para não somar o mesmo treino duas vezes na meta dinâmica. Por isso os textos abaixo dizem que "nenhum dado do perfil é exibido nem sai do relógio" e que o app "guarda no relógio só o horário de início do último treino já contado". O README (seção Privacidade) ainda diz "nada é gravado nem exibido"; vale ajustar lá também (não alterei, fora do escopo).
2. **Segurar START nos vívoactive**: segurar o botão de cima ainda não foi validado no relógio real (CLAUDE.md). O texto diz "segure START (ou toque e segure a tela)"; o toque longo cobre os vívoactive de qualquer jeito.
3. **Complicação**: escrita como "para mostradores compatíveis, como o Face It e mostradores Connect IQ que aceitam complicações". Não prometemos os mostradores nativos da Garmin.
4. **Lista de aparelhos**: a descrição cita as famílias (65 modelos); a própria loja mostra a lista oficial a partir do manifest.
5. **Termos de sistema**: PT "Não perturbe", ES "No molestar" (nomes usados nos relógios Garmin). Glance: PT "resumo (glance)", ES "vistazo (glance)". Mostrador: ES "esfera", como no Garmin em espanhol. DE: "Nicht stören", "Übersicht (Glance)", "Zifferblatt". FR: "Ne pas déranger", "résumé (glance)", "cadran". IT: "Non disturbare", "riepilogo (glance)", "quadrante". O nome Garmin de glance em DE/FR/IT deve ser confirmado num relógio nesses idiomas; por isso aparece sempre "(Glance)" ao lado.
6. **Idiomas**: as descrições completas dos 6 idiomas listam os 6 idiomas do app (atualizado na 1.1.0). A seção 5c (1.0.0) fica como histórico.
7. **Tratamento**: DE usa "du" (tom atual das lojas e do marketing Garmin em alemão); FR usa "vous" (como a Garmin em francês); IT usa "tu" (como os manuais Garmin em italiano: "premi", "tieni premuto").
8. **Sem tela de toque**: a descrição diz "relógios sem tela de toque" em vez de citar o Forerunner 255, porque a 1.1.0 inclui outros aparelhos só com botões.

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
Water Reminder helps you drink enough water every day, with reminders that know when to stay quiet:
• They never wake you up at night: only in your reminder hours, never in sleep hours or Do Not Disturb
• Silent during your workout
• No reminder right after you log a drink

Log a drink with one press and build a streak of days with your goal reached. Everything runs on the watch: no phone, no internet, no account.

QUICK ANSWERS
Why didn't I get a reminder? None is sent outside your hours or active days, when paused today, in Do Not Disturb or sleep hours, during a workout, once your goal is reached, when you're on pace or if you drank less than one interval ago.
Turned on "On wrist only" and get no reminders? Check that wrist heart rate is on. No reminder is sent while the watch is off your wrist, lying still or charging.
Why does the reminder have no sound? Reminder sound and vibration follow your watch's alert settings; the app can't change them.
How do I switch between ml and oz? Settings, Units: automatic (follows your watch), metric or imperial.

QUICK LOGGING
• Hold START for 1.5 seconds (or touch and hold the screen) to add your favorite bottle
• Or open Add water and pick your bottle, one of your quick amounts (editable in Settings) or a custom amount
• Logged by mistake? Undo right after logging, or open the Today list to see every drink with its time and delete any one

SMART REMINDERS
• Reminders work with the app closed: every hour from 8 AM to 10 PM, or your own start, end, interval (30 min to 3 h) and active days. Need a break? "Pause today"
• Pace mode (on by default): you're reminded only when you're behind the expected pace for the day
• Log your bottle or a smaller amount straight from the reminder
• Evening summary 1 hour before reminders end: how much is left, or a streak record within reach. At most once a day

GOALS THAT FOLLOW YOUR TRAINING
• Daily goal by weight (35 ml per kg) or set manually
• Smart goal (optional): adds 500 ml per hour of workout, up to 1,500 ml per day
• After a workout, a notification asks if you drank during it, with a button to log your bottle

ACHIEVEMENTS
• Current and best streak, with a heads-up when your record is close
• Last 7 days chart with your goal line, and a 30-day calendar
• Milestones: 7, 30, 100 and 365-day streaks, and 100 L of water
• Stats: 7-day average, lifetime total, days with goal reached in the last 30 days and your best day
• Animation and vibration for your goal, a new record or a medal, with the sound you choose for each: preview it or pick "No sound" (Settings, Sounds; not on vívoactive)

ALWAYS IN SIGHT
• Glance with today's summary, your pace and the time of the next reminder
• Pace marker on the ring and in the glance: where you should be right now
• Complication with today's progress (%) for compatible watch faces (Face It, Connect IQ faces)

MADE FOR YOUR WATCH
• Full control with buttons and with touch: on watches without a touchscreen, everything works with the buttons
• English, German, French, Italian, Portuguese and Spanish, following your watch language
• Your data is kept when the app is updated

COMPATIBLE DEVICES
Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive, Approach (65 models)

PRIVACY
Water Reminder is 100% offline. It never connects to your phone or to the internet, and nothing leaves your watch. The app does not request the communication permission: you can check the permission list on this page.
• Permissions: background (reminders), notifications, user profile (only workout times and sleep hours, never shown or shared) and complication publisher (only today's %)

Enjoying Water Reminder? Please rate it on this page: it helps other people find it.
```

### PT

```text
O Water Reminder ajuda você a beber água suficiente todos os dias, com lembretes que sabem a hora de ficar quietos:
• Não acordam você de madrugada: só no horário dos lembretes, nunca no horário de sono nem no "Não perturbe"
• Calados durante o treino
• Não lembram logo depois que você registrou

Registre em um clique e mantenha uma sequência de dias com a meta batida. Tudo funciona no relógio: sem celular, sem internet, sem conta.

PERGUNTAS RÁPIDAS
Por que não recebi lembrete? Não há lembrete fora do horário ou dos dias ativos, com "Pausar hoje", no "Não perturbe" ou no horário de sono, durante um treino, com a meta batida, quando você está no ritmo ou se bebeu há menos de um intervalo.
Liguei "Só no pulso" e não recebo lembretes? Confira se a FC no pulso está ligada. Não há lembrete com o relógio fora do pulso, parado ou carregando.
Por que o aviso não tem som? O som e a vibração dos lembretes seguem os alertas do relógio; o app não consegue mudá-los.
Como trocar ml/oz? Em Ajustes, Unidades: automático (segue o relógio), métrico ou imperial.

REGISTRO RÁPIDO
• Segure START por 1,5 segundo (ou toque e segure a tela) para adicionar sua garrafa favorita
• Ou abra Beber água e escolha sua garrafa, uma das suas quantidades rápidas (editáveis em Ajustes) ou uma quantidade personalizada
• Registrou sem querer? Desfaça logo depois, ou abra a lista Hoje para ver cada registro com a hora e apagar qualquer um

LEMBRETES INTELIGENTES
• Os lembretes funcionam com o app fechado: de hora em hora das 8h às 22h, ou com início, fim, intervalo (de 30 min a 3 h) e dias ativos escolhidos por você. Quer um descanso? "Pausar hoje"
• Por ritmo (ligado por padrão): você só é lembrado quando está atrás do ritmo esperado para o dia
• Registre sua garrafa ou uma quantidade menor direto no lembrete
• Resumo da noite, 1 hora antes do fim dos lembretes: quanto falta ou um recorde de sequência ao seu alcance. No máximo uma vez por dia

METAS QUE ACOMPANHAM SEU TREINO
• Meta diária pelo peso (35 ml por kg) ou manual
• Meta dinâmica (opcional): soma 500 ml por hora de treino, até 1.500 ml por dia
• Ao terminar um treino, uma notificação pergunta se você bebeu, com um botão para registrar sua garrafa

CONQUISTAS
• Sequência atual e melhor sequência, com aviso quando o recorde está perto
• Gráfico dos últimos 7 dias com a linha da meta e calendário de 30 dias
• Medalhas: sequências de 7, 30, 100 e 365 dias e 100 L de água
• Estatísticas: média dos últimos 7 dias, total bebido, dias com meta batida nos últimos 30 dias e seu melhor dia
• Animação e vibração ao bater a meta, fazer um novo recorde ou ganhar uma medalha, com o som que você escolher para cada um: ouça a prévia ou escolha "Sem som" (Ajustes, Sons; exceto vívoactive)

SEMPRE À VISTA
• Resumo (glance) com o dia de hoje, seu ritmo e o horário do próximo lembrete
• Marcador de ritmo no anel e no resumo: onde você deveria estar agora
• Complicação com o progresso do dia (%) para mostradores compatíveis (Face It, mostradores Connect IQ)

FEITO PARA O SEU RELÓGIO
• Controle completo por botões e por toque: nos relógios sem tela de toque, tudo funciona pelos botões
• Português, inglês, espanhol, alemão, francês e italiano, conforme o idioma do relógio
• Seus dados são mantidos quando o app é atualizado

APARELHOS COMPATÍVEIS
Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive, Approach (65 modelos)

PRIVACIDADE
O Water Reminder é 100% offline. Ele nunca se conecta ao celular nem à internet, e nenhum dado sai do relógio. O app não pede a permissão de comunicação: confira na lista de permissões desta página.
• Permissões: segundo plano (lembretes), notificações, perfil do usuário (só horários de treino e de sono, nunca exibidos nem compartilhados) e publicação de complicação (só o % do dia)

Gostou do Water Reminder? Avalie o app nesta página: isso ajuda outras pessoas a encontrá-lo.
```

### ES

```text
Water Reminder te ayuda a beber suficiente agua todos los días, con recordatorios que saben cuándo callar:
• No te despiertan de madrugada: solo en tu horario de recordatorios, nunca en tu horario de sueño ni en "No molestar"
• En silencio durante el entrenamiento
• No te avisan justo después de un registro

Registra con una sola pulsación y mantén una racha de días con la meta cumplida. Todo funciona en el reloj: sin teléfono, sin internet, sin cuenta.

PREGUNTAS RÁPIDAS
¿Por qué no recibí un recordatorio? No hay avisos fuera de tu horario o de los días activos, con "Pausar hoy", en "No molestar" o en tu horario de sueño, durante un entrenamiento, con la meta cumplida, si vas al ritmo o si bebiste hace menos de un intervalo.
¿"Solo en muñeca" activado y sin avisos? Activa la FC de muñeca; con el reloj quieto, fuera de la muñeca o cargando no hay avisos.
¿Por qué el aviso no tiene sonido? El sonido y la vibración siguen las alertas del reloj; la app no puede cambiarlos.
¿Cómo cambio entre ml y oz? En Ajustes, Unidades: automático (según el reloj), métrico o imperial.

REGISTRO RÁPIDO
• Mantén pulsado START 1,5 segundos (o mantén el dedo en la pantalla) para añadir tu botella favorita
• O abre Añadir agua y elige tu botella, una de tus cantidades rápidas (editables en Ajustes) o una cantidad personalizada
• ¿Te equivocaste? Deshaz justo después, o abre la lista Hoy para ver cada registro con su hora y borrar el que quieras

RECORDATORIOS INTELIGENTES
• Los recordatorios funcionan con la app cerrada: cada hora de 8:00 a 22:00, o con el inicio, el fin, el intervalo (de 30 min a 3 h) y los días activos que elijas. ¿Un descanso? "Pausar hoy"
• Por ritmo (activado por defecto): solo te avisa cuando vas por detrás del ritmo esperado del día
• Registra tu botella o una cantidad menor desde el recordatorio
• Resumen de la noche, 1 hora antes del fin de los recordatorios: cuánto falta o un récord de racha a tu alcance. Como máximo una vez al día

METAS QUE SIGUEN TU ENTRENAMIENTO
• Meta diaria según tu peso (35 ml por kg) o manual
• Meta dinámica (opcional): suma 500 ml por hora de entrenamiento, hasta 1500 ml al día
• Al terminar un entrenamiento, una notificación te pregunta si bebiste, con un botón para registrar tu botella

LOGROS
• Racha actual y mejor racha, con un aviso cuando el récord está cerca
• Gráfico de los últimos 7 días con la línea de la meta y calendario de 30 días
• Medallas: rachas de 7, 30, 100 y 365 días y 100 L de agua
• Estadísticas: promedio de los últimos 7 días, total bebido, días con la meta cumplida en los últimos 30 días y tu mejor día
• Animación y vibración al cumplir la meta, lograr un nuevo récord o ganar una medalla, con el sonido que elijas para cada uno: escucha la vista previa o elige "Sin sonido" (Ajustes, Sonidos; excepto vívoactive)

SIEMPRE A LA VISTA
• Vistazo (glance) con el resumen de hoy, tu ritmo y la hora del próximo recordatorio
• Marcador de ritmo en el anillo y en el vistazo: dónde deberías estar ahora
• Complicación con el progreso del día (%) para esferas compatibles (Face It, esferas Connect IQ)

HECHO PARA TU RELOJ
• Control completo con botones y pantalla táctil; sin pantalla táctil, todo funciona con los botones
• Español, inglés, portugués, alemán, francés e italiano, según el idioma del reloj

DISPOSITIVOS COMPATIBLES
Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive, Approach (65 modelos)

PRIVACIDAD
Water Reminder es 100 % sin conexión. Nunca se conecta al teléfono ni a internet, y ningún dato sale del reloj. La app no pide el permiso de comunicación (ver permisos en esta página).
• Permisos: segundo plano (recordatorios), notificaciones, perfil de usuario (solo horarios de entrenamiento y de sueño, nunca mostrados ni compartidos) y publicación de complicaciones (solo el % del día)

¿Te gusta Water Reminder? Califícala en esta página: ayuda a que otras personas la encuentren.
```

### DE

```text
Water Reminder hilft dir, jeden Tag genug Wasser zu trinken, mit Erinnerungen, die wissen, wann sie still sein sollen:
• Sie wecken dich nie nachts: nur in deinen Erinnerungszeiten, nie in der Schlafenszeit oder bei „Nicht stören“
• Stumm während des Trainings
• Keine Erinnerung direkt nach einem Eintrag

Erfasse ein Getränk mit einem Tastendruck und baue eine Serie von Tagen mit erreichtem Ziel auf. Alles läuft auf der Uhr: kein Handy, kein Internet, kein Konto.

KURZE ANTWORTEN
Warum kam keine Erinnerung? Es gibt keine außerhalb deiner Zeiten oder aktiven Tage, bei „Heute Pause“, bei „Nicht stören“ oder in der Schlafenszeit, während eines Trainings, nach Erreichen des Ziels, wenn du im Plan liegst oder vor weniger als einem Intervall getrunken hast.
„Nur am Arm“ an, aber keine Erinnerung? Prüfe, ob die HF-Messung am Handgelenk an ist. Abgelegt oder beim Laden: keine Erinnerung.
Warum hat die Erinnerung keinen Ton? Ton und Vibration folgen den Alarmeinstellungen der Uhr, nicht der App.
Wie wechsle ich zwischen ml und oz? Einstellungen, Einheiten: automatisch (wie die Uhr), metrisch oder imperial.

SCHNELL ERFASSEN
• Halte START 1,5 Sekunden gedrückt (oder den Bildschirm), um deine Lieblingsflasche hinzuzufügen
• Oder öffne Trinken und wähle deine Flasche, eine deiner Schnellmengen (in den Einstellungen änderbar) oder eine eigene Menge
• Versehentlich erfasst? Direkt danach rückgängig machen oder einen beliebigen Eintrag in der Liste „Heute“ (mit Uhrzeit) löschen

INTELLIGENTE ERINNERUNGEN
• Erinnerungen funktionieren bei geschlossener App: stündlich von 8 bis 22 Uhr oder mit eigenem Beginn, Ende, Intervall (30 Min. bis 3 Std.) und aktiven Tagen. Pause nötig? „Heute Pause“
• Nach Plan (standardmäßig an): Du wirst nur erinnert, wenn du hinter dem erwarteten Tagesverlauf liegst
• Erfasse deine Flasche oder eine kleinere Menge aus der Erinnerung
• Abendübersicht 1 Stunde vor Ende der Erinnerungen: wie viel noch fehlt oder ein Serienrekord in Reichweite. Höchstens einmal am Tag

ZIELE, DIE SICH DEINEM TRAINING ANPASSEN
• Tagesziel nach Gewicht (35 ml pro kg) oder manuell
• Auto-Ziel (optional): plus 500 ml pro Trainingsstunde, bis zu 1.500 ml pro Tag
• Nach dem Training fragt eine Benachrichtigung, ob du getrunken hast, mit Taste zum Erfassen deiner Flasche

ERFOLGE
• Aktuelle und beste Serie, mit Hinweis, wenn dein Rekord nah ist
• Diagramm der letzten 7 Tage mit Ziellinie und ein 30-Tage-Kalender
• Medaillen: Serien von 7, 30, 100 und 365 Tagen und 100 L Wasser
• Statistiken: 7-Tage-Durchschnitt, Gesamtmenge, Tage mit erreichtem Ziel (letzte 30) und dein bester Tag
• Animation und Vibration bei erreichtem Ziel, neuem Rekord oder neuer Medaille, mit dem Ton deiner Wahl: vorher anhören oder „Kein Ton“ wählen (Einstellungen, Töne; nicht auf vívoactive)

IMMER IM BLICK
• Übersicht (Glance) mit dem heutigen Stand, deinem Plan-Status und der Uhrzeit der nächsten Erinnerung
• Plan-Markierung auf dem Ring und in der Übersicht: wo du jetzt stehen solltest
• Komplikation mit dem heutigen Fortschritt (%) für kompatible Zifferblätter (Face It, Connect IQ-Zifferblätter)

FÜR DEINE UHR GEMACHT
• Volle Bedienung per Tasten und Touch; ohne Touchscreen geht alles mit den Tasten
• Deutsch, Englisch, Französisch, Italienisch, Portugiesisch und Spanisch, je nach Sprache der Uhr

KOMPATIBLE GERÄTE
Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive, Approach (65 Modelle)

DATENSCHUTZ
100 % offline: Die App verbindet sich nie mit Handy oder Internet, keine Daten verlassen deine Uhr, und sie fordert keine Kommunikationsberechtigung an (siehe Berechtigungen auf dieser Seite).
• Berechtigungen: Hintergrund (Erinnerungen), Benachrichtigungen, Benutzerprofil (nur Trainings- und Schlafzeiten, nie angezeigt oder geteilt) und Komplikationen (nur der heutige %-Wert)

Gefällt dir Water Reminder? Bewerte die App auf dieser Seite: Das hilft anderen, sie zu finden.
```

### FR

```text
Water Reminder vous aide à boire assez d'eau chaque jour, avec des rappels qui savent se taire :
• Ils ne vous réveillent jamais la nuit : uniquement à vos heures de rappel, ni pendant le sommeil ni en « Ne pas déranger »
• Silencieux pendant l'entraînement
• Pas de rappel juste après un enregistrement

Enregistrez d'une seule pression et enchaînez les jours avec l'objectif atteint. Tout fonctionne sur la montre : pas de téléphone, pas d'internet, pas de compte.

QUESTIONS RAPIDES
Pourquoi pas de rappel ? Aucun rappel hors de vos heures ou jours actifs, en « Pause du jour », en « Ne pas déranger » ou pendant le sommeil, pendant un entraînement, objectif atteint, si vous êtes dans le rythme ou si vous avez bu il y a moins d'un intervalle.
« Si portée » activé et aucun rappel ? Vérifiez que la FC au poignet est activée. Aucun rappel si la montre est retirée, immobile ou en charge.
Pourquoi le rappel est-il sans son ? Le son et la vibration des rappels suivent les alertes de la montre, pas l'app.
Comment passer de ml à oz ? Paramètres, Unités : automatique (selon la montre), métrique ou impérial.

SAISIE RAPIDE
• Maintenez START 1,5 seconde (ou le doigt sur l'écran) pour ajouter votre gourde favorite
• Ou ouvrez Ajout d'eau : votre gourde, une quantité rapide (modifiable dans Paramètres) ou personnalisée
• Une erreur ? Annulez juste après, ou supprimez n'importe quelle prise de la liste Aujourd'hui, avec son heure

RAPPELS INTELLIGENTS
• Les rappels fonctionnent même app fermée : toutes les heures de 8 h à 22 h, ou avec vos propres début, fin, intervalle (30 min à 3 h) et jours actifs. Une pause ? « Pause du jour »
• Rythme (activé par défaut) : un rappel seulement si vous êtes en retard sur le rythme prévu
• Enregistrez votre gourde ou une quantité plus petite depuis le rappel
• Résumé du soir, 1 heure avant la fin des rappels : ce qu'il reste, ou un record de série à portée. Une fois par jour au plus

DES OBJECTIFS QUI SUIVENT VOTRE ENTRAÎNEMENT
• Objectif quotidien selon le poids (35 ml par kg) ou manuel
• Objectif auto (facultatif) : ajoute 500 ml par heure d'entraînement, jusqu'à 1 500 ml par jour
• Après un entraînement, une notification demande si vous avez bu, avec un bouton pour enregistrer votre gourde

RÉUSSITES
• Série actuelle et meilleure série, avec un signal quand votre record est proche
• Graphique des 7 derniers jours avec la ligne d'objectif, et calendrier de 30 jours
• Médailles : séries de 7, 30, 100 et 365 jours, et 100 L d'eau
• Statistiques : moyenne sur 7 jours, total bu, jours avec objectif atteint sur 30 jours et meilleur jour
• Animation et vibration pour l'objectif, un nouveau record ou une médaille, avec le son de votre choix : écoutez-le ou choisissez « Aucun son » (Paramètres, Sons ; sauf vívoactive)

TOUJOURS EN VUE
• Résumé (glance) avec le bilan du jour, votre rythme et l'heure du prochain rappel
• Repère de rythme sur l'anneau et dans le résumé : où vous devriez en être
• Complication avec la progression du jour (%) pour les cadrans compatibles (Face It, cadrans Connect IQ)

CONÇU POUR VOTRE MONTRE
• Contrôle complet par boutons et écran tactile ; sans écran tactile, tout se fait aux boutons
• Français, anglais, allemand, italien, portugais et espagnol, selon la langue de la montre

APPAREILS COMPATIBLES
Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive, Approach (65 modèles)

CONFIDENTIALITÉ
100 % hors ligne : l'app ne se connecte jamais au téléphone ni à internet, aucune donnée ne quitte la montre et elle ne demande pas l'autorisation de communication (voir la liste des autorisations sur cette page).
• Autorisations : arrière-plan (rappels), notifications, profil utilisateur (uniquement heures d'entraînement et de sommeil, jamais affichées ni partagées) et complications (uniquement le % du jour)

Vous aimez Water Reminder ? Notez l'app sur cette page : cela aide d'autres personnes à la trouver.
```

### IT

```text
Water Reminder ti aiuta a bere abbastanza acqua ogni giorno, con promemoria che sanno quando tacere:
• Non ti svegliano mai di notte: solo nelle ore dei promemoria, mai nelle ore di sonno o in "Non disturbare"
• Silenziosi durante l'allenamento
• Nessun promemoria subito dopo una registrazione

Registra con una sola pressione e costruisci una serie di giorni con l'obiettivo raggiunto. Tutto funziona sull'orologio: niente telefono, niente internet, nessun account.

DOMANDE RAPIDE
Perché non ho ricevuto un promemoria? Non arriva fuori dalle tue ore o dai giorni attivi, con "Pausa oggi", in "Non disturbare" o nelle ore di sonno, durante un allenamento, a obiettivo raggiunto, se sei in ritmo o se hai bevuto meno di un intervallo fa.
"Solo al polso" attivo e nessun promemoria? Verifica che la FC al polso sia attiva. Nessun promemoria con l'orologio tolto, fermo o in carica.
Perché il promemoria non ha suono? Suono e vibrazione dei promemoria seguono gli avvisi dell'orologio, non l'app.
Come passo da ml a oz? Impostazioni, Unità: automatico (come l'orologio), metrico o imperiale.

REGISTRAZIONE RAPIDA
• Tieni premuto START per 1,5 secondi (o il dito sullo schermo) per aggiungere la tua borraccia preferita
• Oppure apri Bere acqua e scegli la borraccia, una delle tue quantità rapide (modificabili in Impostazioni) o una quantità personalizzata
• Registrato per errore? Annulla subito dopo, oppure elimina qualsiasi registrazione dall'elenco Oggi, con l'ora

PROMEMORIA INTELLIGENTI
• I promemoria funzionano anche con l'app chiusa: ogni ora dalle 8 alle 22, oppure con inizio, fine, intervallo (da 30 min a 3 h) e giorni attivi scelti da te. Una pausa? "Pausa oggi"
• Ritmo (attivo di default): ricevi un promemoria solo se sei indietro rispetto al ritmo previsto
• Registra la borraccia o una quantità minore dal promemoria
• Riepilogo serale, 1 ora prima della fine dei promemoria: quanto manca o un record di serie a portata di mano. Al massimo una volta al giorno

OBIETTIVI CHE SEGUONO IL TUO ALLENAMENTO
• Obiettivo giornaliero in base al peso (35 ml per kg) o manuale
• Obiettivo auto (facoltativo): aggiunge 500 ml per ora di allenamento, fino a 1.500 ml al giorno
• Dopo un allenamento, una notifica ti chiede se hai bevuto, con un pulsante per registrare la borraccia

TRAGUARDI
• Serie attuale e serie migliore, con un avviso quando il record è vicino
• Grafico degli ultimi 7 giorni con la linea dell'obiettivo e calendario di 30 giorni
• Medaglie: serie di 7, 30, 100 e 365 giorni e 100 L d'acqua
• Statistiche: media di 7 giorni, totale bevuto, giorni con obiettivo raggiunto su 30 e giorno migliore
• Animazione e vibrazione per l'obiettivo, un nuovo record o una medaglia, con il suono che scegli: ascolta l'anteprima o scegli "Nessun suono" (Impostazioni, Suoni; non su vívoactive)

SEMPRE IN VISTA
• Riepilogo (glance) con il resoconto di oggi, il tuo ritmo e l'ora del prossimo promemoria
• Indicatore di ritmo sull'anello e nel riepilogo: dove dovresti essere adesso
• Complicazione con l'avanzamento del giorno (%) per i quadranti compatibili (Face It, quadranti Connect IQ)

FATTO PER IL TUO OROLOGIO
• Controllo completo con tasti e touchscreen; senza touchscreen tutto funziona con i tasti
• Italiano, inglese, francese, tedesco, portoghese e spagnolo, in base alla lingua dell'orologio

DISPOSITIVI COMPATIBILI
Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive, Approach (65 modelli)

PRIVACY
100% offline: l'app non si collega mai al telefono né a internet, nessun dato lascia l'orologio e non richiede l'autorizzazione di comunicazione (vedi l'elenco delle autorizzazioni in questa pagina).
• Autorizzazioni: background (promemoria), notifiche, profilo utente (solo orari di allenamento e di sonno, mai mostrati né condivisi) e complicazioni (solo la % del giorno)

Ti piace Water Reminder? Valuta l'app in questa pagina: aiuta altre persone a trovarla.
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

Optional "On wrist only" setting (off by default): when on, the app reads the watch's own heart rate only at reminder time, to skip reminders when the watch is off your wrist. The reading is never stored or sent, and it needs no extra permission.
```

### PT

```text
O Water Reminder é 100% offline. Ele nunca se conecta ao celular nem à internet, não tem conta nem anúncios, e nenhum dado sai do relógio. Todos os dados (água registrada, meta, sequências, histórico e ajustes) ficam salvos só no relógio.

Permissões e para que o app as usa:
• Background (segundo plano): permite que os lembretes e a pergunta pós-treino funcionem com o app fechado.
• Notificações: mostra os lembretes, o resumo da noite e a pergunta pós-treino.
• Perfil do usuário: lê só o início e a duração dos treinos (para a meta dinâmica e a pergunta pós-treino) e o horário de sono configurado no relógio (para silenciar os lembretes enquanto você dorme). O horário de sono nunca é gravado nem exibido. Dos treinos, o app guarda no relógio só o horário de início do último treino já contado, para não contá-lo duas vezes. Nenhum dado do perfil é exibido nem sai do relógio.
• Publicação de complicação: compartilha só o progresso do dia (%) com os mostradores que você escolher usar. Nenhum outro dado é compartilhado.

Ajuste opcional "Só no pulso" (desligado por padrão): quando ligado, o app lê a FC do próprio relógio só na hora do lembrete, para não lembrar com o relógio fora do pulso. A leitura nunca é gravada nem enviada, e não precisa de permissão extra.
```

### ES

```text
Water Reminder es 100 % sin conexión. Nunca se conecta al teléfono ni a internet, no tiene cuenta ni anuncios, y ningún dato sale del reloj. Todos los datos (agua registrada, meta, rachas, historial y ajustes) se guardan solo en el reloj.

Permisos y para qué los usa la app:
• Background (segundo plano): permite que los recordatorios y la pregunta después del entrenamiento funcionen con la app cerrada.
• Notificaciones: muestra los recordatorios, el resumen de la noche y la pregunta después del entrenamiento.
• Perfil de usuario: lee solo el inicio y la duración de los entrenamientos (para la meta dinámica y la pregunta después del entrenamiento) y el horario de sueño configurado en el reloj (para silenciar los recordatorios mientras duermes). El horario de sueño nunca se guarda ni se muestra. De los entrenamientos, la app guarda en el reloj solo la hora de inicio del último entrenamiento ya contado, para no contarlo dos veces. Ningún dato del perfil se muestra ni sale del reloj.
• Publicación de complicaciones: comparte solo el progreso del día (%) con las esferas que elijas usar. No se comparte ningún otro dato.

Ajuste opcional "Solo en muñeca" (desactivado por defecto): si está activado, la app lee la FC del propio reloj solo en el momento del recordatorio, para no avisar con el reloj fuera de la muñeca. La lectura nunca se guarda ni se envía, y no requiere permisos adicionales.
```

### DE

```text
Water Reminder ist zu 100 % offline. Die App verbindet sich nie mit dem Handy oder dem Internet, hat kein Konto und keine Werbung, und keine Daten verlassen deine Uhr. Alle Daten (erfasstes Wasser, Ziel, Serien, Verlauf und Einstellungen) werden nur auf der Uhr gespeichert.

Berechtigungen und wofür die App sie nutzt:
• Hintergrund (Background): damit Erinnerungen und die Frage nach dem Training auch bei geschlossener App funktionieren.
• Benachrichtigungen: zeigt die Erinnerungen, die Abendübersicht und die Frage nach dem Training an.
• Benutzerprofil: liest nur Startzeit und Dauer deiner Trainings (für das Auto-Ziel und die Frage nach dem Training) und die auf der Uhr eingestellte Schlafenszeit (damit die Erinnerungen stumm bleiben, während du schläfst). Die Schlafenszeit wird nie gespeichert oder angezeigt. Von den Trainings speichert die App auf der Uhr nur die Startzeit des zuletzt gezählten Trainings, damit es nicht doppelt gezählt wird. Nichts aus deinem Profil wird angezeigt oder verlässt die Uhr.
• Komplikationen veröffentlichen: teilt nur den heutigen Fortschritt (%) mit den Zifferblättern, die du verwendest. Keine anderen Daten werden geteilt.

Optionale Einstellung „Nur am Arm“ (standardmäßig aus): Wenn sie aktiv ist, liest die App die Herzfrequenz der Uhr nur zum Zeitpunkt der Erinnerung, um keine Erinnerung zu senden, wenn die Uhr nicht getragen wird. Der Wert wird nie gespeichert oder gesendet, und es ist keine zusätzliche Berechtigung nötig.
```

### FR

```text
Water Reminder est 100 % hors ligne. L'app ne se connecte jamais au téléphone ni à internet, n'a ni compte ni publicité, et aucune donnée ne quitte votre montre. Toutes les données (eau enregistrée, objectif, séries, historique et paramètres) sont stockées uniquement sur la montre.

Autorisations et leur utilisation :
• Arrière-plan (Background) : permet aux rappels et à la question après l'entraînement de fonctionner app fermée.
• Notifications : affiche les rappels, le résumé du soir et la question après l'entraînement.
• Profil utilisateur : lit uniquement l'heure de début et la durée de vos entraînements (pour l'objectif auto et la question après l'entraînement) et les heures de sommeil réglées sur la montre (pour garder les rappels silencieux pendant que vous dormez). Vos heures de sommeil ne sont jamais enregistrées ni affichées. Des entraînements, l'app conserve sur la montre uniquement l'heure de début du dernier entraînement déjà compté, pour ne pas le compter deux fois. Aucune donnée du profil n'est affichée ni ne quitte la montre.
• Publication de complications : partage uniquement la progression du jour (%) avec les cadrans que vous choisissez d'utiliser. Aucune autre donnée n'est partagée.

Réglage optionnel « Si portée » (désactivé par défaut) : s’il est activé, l’app lit la fréquence cardiaque de la montre uniquement au moment du rappel, pour ne pas vous rappeler quand la montre n’est pas portée. La mesure n’est jamais enregistrée ni envoyée, et aucune autorisation supplémentaire n’est nécessaire.
```

### IT

```text
Water Reminder è 100% offline. Non si collega mai al telefono né a internet, non ha account né pubblicità, e nessun dato lascia l'orologio. Tutti i dati (acqua registrata, obiettivo, serie, cronologia e impostazioni) sono salvati solo sull'orologio.

Autorizzazioni e a cosa servono:
• Background (in secondo piano): permette ai promemoria e alla domanda dopo l'allenamento di funzionare con l'app chiusa.
• Notifiche: mostra i promemoria, il riepilogo serale e la domanda dopo l'allenamento.
• Profilo utente: legge solo l'ora di inizio e la durata degli allenamenti (per l'obiettivo auto e la domanda dopo l'allenamento) e le ore di sonno impostate sull'orologio (per tenere silenziosi i promemoria mentre dormi). Le ore di sonno non vengono mai salvate né mostrate. Degli allenamenti, l'app conserva sull'orologio solo l'ora di inizio dell'ultimo allenamento già conteggiato, per non contarlo due volte. Nessun dato del profilo viene mostrato o lascia l'orologio.
• Pubblicazione di complicazioni: condivide solo l'avanzamento del giorno (%) con i quadranti che scegli di usare. Nessun altro dato viene condiviso.

Impostazione facoltativa «Solo al polso» (disattivata per impostazione predefinita): se attiva, l’app legge la frequenza cardiaca dell’orologio solo al momento del promemoria, per non avvisarti quando l’orologio non è indossato. Il valore non viene mai salvato né inviato e non serve alcuna autorizzazione aggiuntiva.
```

---

## 5. Novidades da versão 1.3.1 ("What's new")

Sem ">" nem setas. Correção confirmada pelo usuário no FR265 real (Clássico mudo; os outros sons tocaram).

### EN

```text
• Fix: the Classic sound was silent on Forerunner 265 and similar models. It now plays like the other sounds
```

### PT

```text
• Correção: o som Clássico não tocava no Forerunner 265 e em modelos parecidos. Agora toca como os outros sons
```

### ES

```text
• Corrección: el sonido Clásico no sonaba en el Forerunner 265 y modelos similares. Ahora suena como los demás
```

### DE

```text
• Behoben: Der Ton „Klassisch“ war auf der Forerunner 265 und ähnlichen Modellen stumm. Jetzt ertönt er wie die anderen Töne
```

### FR

```text
• Correctif : le son Classique était muet sur la Forerunner 265 et les modèles similaires. Il est maintenant joué comme les autres sons
```

### IT

```text
• Correzione: il suono Classico era muto sul Forerunner 265 e modelli simili. Ora suona come gli altri suoni
```

## 5.0 Novidades da versão 1.3.0 ("What's new")

Sem ">" nem setas. Nomes iguais aos do app: `NotifWrist` (ajuste), `SetNotifications` (Lembretes/Alertas/Erinnerungen/Rappels/Promemoria), `ToneBird`/`ToneAlert`. Sons: "disponíveis" (não "tocam"), porque o Forerunner 265 e afins podem ter `TONE_*` mudo no relógio real (`docs/sounds-1.2.0.md`).

### EN

```text
• New optional setting "On wrist only" (Reminders, in Settings; off by default): no reminders while the watch is off your wrist or charging
• It uses your watch's wrist heart rate, so keep wrist heart rate on. Nothing is stored and nothing leaves the watch
• Bird and Alert sounds now available on Forerunner 265 and other models
```

### PT

```text
• Novo ajuste opcional "Só no pulso" (Lembretes, em Ajustes; desligado por padrão): sem lembretes com o relógio fora do pulso ou carregando
• Usa a FC no pulso do relógio, que precisa estar ligada. Nada é gravado e nada sai do relógio
• Sons Pássaro e Alerta agora disponíveis no Forerunner 265 e em outros modelos
```

### ES

```text
• Nuevo ajuste opcional "Solo en muñeca" (Alertas, en Ajustes; desactivado por defecto): sin avisos con el reloj fuera de la muñeca o cargando
• Usa la FC de muñeca del reloj, que debe estar activada. No se guarda nada y nada sale del reloj
• Sonidos Pájaro y Alerta ahora disponibles en el Forerunner 265 y otros modelos
```

### DE

```text
• Neue optionale Einstellung „Nur am Arm“ (Erinnerungen, in den Einstellungen; standardmäßig aus): keine Erinnerungen, wenn die Uhr abgelegt ist oder lädt
• Nutzt die Herzfrequenzmessung am Handgelenk, die aktiviert sein muss. Nichts wird gespeichert, nichts verlässt die Uhr
• Töne „Vogel“ und „Alarm“ jetzt auch auf Forerunner 265 und weiteren Modellen verfügbar
```

### FR

```text
• Nouveau réglage facultatif « Si portée » (Rappels, dans Paramètres ; désactivé par défaut) : aucun rappel quand la montre est retirée ou en charge
• Utilise la FC au poignet de la montre, qui doit rester activée. Rien n'est enregistré et rien ne quitte la montre
• Sons Oiseau et Alerte désormais disponibles sur la Forerunner 265 et d'autres modèles
```

### IT

```text
• Nuova impostazione facoltativa "Solo al polso" (Promemoria, in Impostazioni; disattivata di default): nessun promemoria con l'orologio tolto o in carica
• Usa la FC al polso dell'orologio, che deve essere attiva. Niente viene salvato e niente lascia l'orologio
• Suoni Uccello e Avviso ora disponibili su Forerunner 265 e altri modelli
```

---

## 5a. Novidades da versão 1.2.0 (histórico)

Sem ">" nem setas (o campo recusa). Nomes iguais aos do app: Sons = `SetSounds`, Sem som = `ToneNone`.

### EN

```text
• Choose the sound for goal reached, new record and medal, with a preview, or pick "No sound" (Sounds, in Settings)
• Sounds now also on fēnix, epix, MARQ, Enduro, Instinct, D2, Descent, Venu and Approach. On these watches they start off: turn them on in Sounds, in Settings
• On Forerunner, sounds stay on, with new melodies on most models
• vívoactive 5 and 6 have no tone generator, so the app plays no sounds on them
• The reminder sound still follows your watch alert settings
```

### PT

```text
• Escolha o som da meta batida, do novo recorde e da medalha, com prévia, ou "Sem som" (Sons, em Ajustes)
• Sons agora também nos fēnix, epix, MARQ, Enduro, Instinct, D2, Descent, Venu e Approach. Nesses relógios eles começam desligados: ative em Sons, em Ajustes
• Nos Forerunner, os sons continuam ligados, com melodias novas na maioria dos modelos
• Os vívoactive 5 e 6 não têm gerador de tom, por isso o app não toca sons neles
• O som do lembrete continua seguindo os alertas do relógio
```

### ES

```text
• Elige el sonido de meta lograda, nuevo récord y medalla, con vista previa, o "Sin sonido" (Sonidos, en Ajustes)
• Sonidos ahora también en fēnix, epix, MARQ, Enduro, Instinct, D2, Descent, Venu y Approach. En estos relojes empiezan desactivados: actívalos en Sonidos, en Ajustes
• En los Forerunner, los sonidos siguen activados, con melodías nuevas en la mayoría de los modelos
• Los vívoactive 5 y 6 no tienen generador de tonos, así que la app no reproduce sonidos en ellos
• El sonido del recordatorio sigue las alertas del reloj
```

### DE

```text
• Wähle den Ton für erreichtes Ziel, neuen Rekord und Medaille, mit Vorschau, oder „Kein Ton“ (Töne, in den Einstellungen)
• Töne jetzt auch auf fēnix, epix, MARQ, Enduro, Instinct, D2, Descent, Venu und Approach. Auf diesen Uhren sind sie zunächst aus: Aktiviere sie unter „Töne“ in den Einstellungen
• Auf Forerunner bleiben die Töne an, auf den meisten Modellen mit neuen Melodien
• vívoactive 5 und 6 haben keinen Tongenerator, daher spielt die App dort keine Töne
• Der Ton der Erinnerung folgt weiterhin den Alarmeinstellungen der Uhr
```

### FR

```text
• Choisissez le son de l'objectif atteint, du nouveau record et de la médaille, avec aperçu, ou « Aucun son » (Sons, dans Paramètres)
• Sons désormais aussi sur fēnix, epix, MARQ, Enduro, Instinct, D2, Descent, Venu et Approach. Sur ces montres, ils sont désactivés au départ : activez-les dans Sons, dans Paramètres
• Sur les Forerunner, les sons restent activés, avec de nouvelles mélodies sur la plupart des modèles
• Les vívoactive 5 et 6 n'ont pas de générateur de tonalités : l'app n'y joue aucun son
• Le son des rappels suit toujours les alertes de la montre
```

### IT

```text
• Scegli il suono per obiettivo raggiunto, nuovo record e medaglia, con anteprima, oppure "Nessun suono" (Suoni, in Impostazioni)
• Suoni ora anche su fēnix, epix, MARQ, Enduro, Instinct, D2, Descent, Venu e Approach. Su questi orologi partono disattivati: attivali in Suoni, in Impostazioni
• Sui Forerunner i suoni restano attivi, con nuove melodie sulla maggior parte dei modelli
• vívoactive 5 e 6 non hanno un generatore di toni, quindi l'app non riproduce suoni
• Il suono del promemoria segue sempre gli avvisi dell'orologio
```

---

## 5b. Novidades da versão 1.1.0 (histórico)

### EN

```text
• 65 Garmin watches: Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive and Approach
• German, French and Italian
• Today list: every drink with its time; delete any entry
• Amounts (in Settings): choose up to 6 amounts for the Add water menu. New defaults: 200, 250, 300, 500, 750 and 1000 ml (100 and 150 ml can be added back in Amounts)
• Reminders: active days and "Pause today"
• Second notification button with a smaller amount (e.g. +250 ml)
• Glance title never cut off
```

### PT

```text
• 65 relógios Garmin: Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive e Approach
• Alemão, francês e italiano
• Lista Hoje: cada registro com a hora; apague qualquer um
• Quantidades (em Ajustes): escolha até 6 quantidades do menu Beber água. Novo padrão: 200, 250, 300, 500, 750 e 1000 ml (100 e 150 ml podem voltar em Quantidades)
• Lembretes: dias ativos e "Pausar hoje"
• Segundo botão na notificação com uma quantidade menor (ex.: +250 ml)
• Título do glance nunca cortado
```

### ES

```text
• 65 relojes Garmin: Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive y Approach
• Alemán, francés e italiano
• Lista Hoy: cada registro con su hora; borra el que quieras
• Cantidades (en Ajustes): elige hasta 6 cantidades del menú Añadir agua. Nuevos valores: 200, 250, 300, 500, 750 y 1000 ml (100 y 150 ml se pueden volver a añadir en Cantidades)
• Recordatorios: días activos y "Pausar hoy"
• Segundo botón en la notificación con una cantidad menor (p. ej., +250 ml)
• El título del vistazo ya no se corta
```

### DE

```text
• 65 Garmin-Uhren: Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive und Approach
• Deutsch, Französisch und Italienisch
• Liste „Heute“: jeder Eintrag mit Uhrzeit; beliebige Einträge löschen
• Mengen (in den Einstellungen): bis zu 6 Mengen für das Menü „Trinken“. Neue Standardwerte: 200, 250, 300, 500, 750 und 1000 ml (100 und 150 ml lassen sich unter „Mengen“ wieder hinzufügen)
• Erinnerungen: aktive Tage und „Heute Pause“
• Zweite Taste in der Benachrichtigung mit einer kleineren Menge (z. B. +250 ml)
• Glance-Titel wird nie abgeschnitten
```

### FR

```text
• 65 montres Garmin : Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive et Approach
• Allemand, français et italien
• Liste Aujourd'hui : chaque prise avec son heure ; supprimez celle que vous voulez
• Quantités (dans Paramètres) : jusqu'à 6 quantités pour le menu Ajout d'eau. Nouvelles valeurs par défaut : 200, 250, 300, 500, 750 et 1000 ml (100 et 150 ml peuvent être rajoutés dans Quantités)
• Rappels : jours actifs et « Pause du jour »
• Second bouton dans la notification avec une quantité plus petite (ex. : +250 ml)
• Le titre du glance n'est plus coupé
```

### IT

```text
• 65 orologi Garmin: Forerunner, fēnix, epix, Enduro, Instinct 3 AMOLED, MARQ, D2, Descent, Venu, vívoactive e Approach
• Tedesco, francese e italiano
• Elenco Oggi: ogni registrazione con l'ora; elimina quella che vuoi
• Quantità (in Impostazioni): fino a 6 quantità per il menu Bere acqua. Nuovi valori predefiniti: 200, 250, 300, 500, 750 e 1000 ml (100 e 150 ml si possono riaggiungere in Quantità)
• Promemoria: giorni e "Pausa oggi"
• Secondo pulsante nella notifica con una quantità minore (es. +250 ml)
• Il titolo del glance non viene più tagliato
```

---

## 5c. Novidades da versão 1.0.0 (histórico)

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
