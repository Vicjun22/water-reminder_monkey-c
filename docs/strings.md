# Strings — WaterReminder (Etapas 1 a 4 + ajustes v0.5.0 + v0.6.0)

> **Estado atual (v1.2.0): 132 chaves** em seis arquivos (EN/PT/ES + DE/FR/IT, mesmas chaves na mesma ordem, os mesmos 18 `scope` e os mesmos placeholders). Ver as seções "v0.6.0", "Alemão, francês e italiano (DE/FR/IT)", "v1.1.0" e "v1.2.0" no fim. `AddUndo` foi removida dos 6 arquivos (item "Desfazer" substituído por "Hoje"). `SetAppSounds` foi removida dos 6 arquivos na implementação da v1.2.0 (o toggle virou o item Sons).

Arquivos:
- `resources/strings/strings.xml` — inglês (padrão e fallback para qualquer outro idioma do relógio)
- `resources-por/strings/strings.xml` — português do Brasil
- `resources-spa/strings/strings.xml` — espanhol neutro
- `resources-deu/strings/strings.xml` — alemão
- `resources-fre/strings/strings.xml` — francês
- `resources-ita/strings/strings.xml` — italiano
- Os três novos ainda precisam do código no `<iq:languages>` do `manifest.xml` (`deu`, `fre`, `ita`), a cargo do programador.

Os três arquivos têm exatamente as mesmas **74 chaves** (estado da v0.5.0, já com as 8 dos ajustes pré-Etapa 5). Nenhuma foi removida ainda: as que vão sair estão marcadas com `[REMOVE]` nos XML e listadas na seção "Etapas 3 e 4" no fim deste arquivo, junto com a tabela das novas.

## Limites usados (pior caso 260×260)

| Posição | Limite |
|---|---|
| Topo/base da tela (títulos de Menu2, HintMore, linha de resultado) | 12–14 caracteres |
| Rótulo central | até 18 |
| Item de menu | até 20 |
| Confirmação (2 linhas) | até 30 |

Contagem = caracteres visíveis no pior caso, com placeholders já substituídos pelo valor mais longo possível. Acentos contam 1.

## Tabela

`!!` = caso crítico (no limite ou perto dele). `!` = atenção.

| id | EN | PT | ES | nº car. (EN/PT/ES) | onde aparece |
|---|---|---|---|---|---|
| AppName | Water Reminder | Lembrete de Água | Aviso de agua | 14 / 16 / 13 | Lista de apps, título do glance, pop-up de wake `!` |
| MainOfGoal | of goal | da meta | de la meta | 7 / 7 / 10 | Principal, centro, sob o total |
| StreakLabel | Streak | Sequência | Racha | 6 / 9 / 5 | Principal, centro-baixo |
| StreakDaysOne | 1 day | 1 dia | 1 día | 5 / 5 / 5 | Principal, ao lado/abaixo do rótulo |
| StreakDaysMany | $1$ days | $1$ dias | $1$ días | 8 / 8 / 8 (com 999) | Idem |
| GoalReached | Goal reached! | Meta atingida! | ¡Meta lograda! | 13 / 14 / 14 | Etapa 3: só na animação de meta (07), y=66% SMALL — ver "Etapas 3 e 4" |
| HintMore | More | Mais | Más | 4 / 4 / 3 | Principal, base (dica de mais opções) |
| AddWaterTitle | Add water | Adicionar água | Añadir agua | 9 / 14 / 11 | Título Menu2 (topo) `!!` |
| Added500 | +500 ml | +500 ml | +500 ml | 7 / 7 / 7 | Aviso no centro após segurar START |
| OptionsTitle | Options | Opções | Opciones | 7 / 6 / 8 | Título Menu2 (topo) |
| OptGoalWeight | Goal by weight | Meta por peso | Meta por peso | 14 / 13 / 13 | Item de menu |
| OptGoalManual | Manual goal | Meta manual | Meta manual | 11 / 11 / 11 | Item de menu |
| OptSettings | Settings | Configurações | Configuración | 8 / 13 / 13 | Item de menu |
| WeightTitle | Weight | Peso | Peso | 6 / 4 / 4 | Tela de peso, topo |
| WeightGoalResult | Goal: $1$ ml | Meta: $1$ ml | Meta: $1$ ml | 14 / 14 / 14 (com 7.000) | Tela de peso, base `!!` |
| ManualGoalTitle | Daily goal | Meta diária | Meta diaria | 10 / 11 / 11 | Tela de meta manual, topo |
| SettingsTitle | Settings | Configurações | Configuración | 8 / 13 / 13 | Título Menu2 (topo) `!` |
| SetVibration | Vibration | Vibração | Vibración | 9 / 8 / 9 | Item de menu (toggle) |
| SetResetToday | Reset today | Zerar hoje | Reiniciar hoy | 11 / 10 / 13 | Item de menu |
| ConfirmResetToday | Reset today's total? | Zerar o total de hoje? | ¿Reiniciar el total de hoy? | 20 / 22 / 28 | Confirmação, 2 linhas `!` |
| SetAbout | About | Sobre | Acerca de | 5 / 5 / 9 | Item de menu — **removida** na Etapa 2 (substituída por SetVersion) |
| AboutVersion | Version $1$ | Versão $1$ | Versión $1$ | 13 / 12 / 13 (com 1.0.0) | Sub-rótulo Sobre — **removida** na Etapa 2 |
| UnitMl | ml | ml | ml | 2 | Ao lado de números |
| UnitKg | kg | kg | kg | 2 | Tela de peso, ao lado do número |

## Casos críticos

1. **AddWaterTitle (PT "Adicionar água", 14)** — no teto do topo. Se não couber no título do Menu2 em 260×260, usar **"Adicionar"** (9); o contexto (lista de ml) já deixa claro.
2. **WeightGoalResult (14 com "Meta: 7.000 ml")** — fica na base, onde a corda é curta. 200 kg × 35 ml = 7.000 ml, acima do máximo da meta manual (6.000). Opções: (a) limitar a meta por peso a 6.000 ml (recomendado por coerência com a meta manual; o texto continua com 14 caracteres); (b) se ainda não couber, desenhar só "$1$ ml" na base e o rótulo "Meta" uma linha acima, ou usar fonte menor. Validar no simulador fr255 em PT/ES.
3. **SettingsTitle (PT "Configurações" / ES "Configuración", 13)** — cabe, mas é largo (letras largas: "C", "ç", "õ"). Alternativa curta se truncar: **"Ajustes"** (7, válido em PT e ES). OptSettings pode manter a forma longa (item de menu tem mais espaço).
4. **ConfirmResetToday (ES, 28)** — dentro dos 30, em 2 linhas: "¿Reiniciar el total" / "de hoy?". Alternativa mais curta: "¿Borrar el total de hoy?" (24).
5. **AppName (PT, 16)** — no título do glance pode truncar em 260×260. Alternativa: "Lembrete Água" não soa natural; se precisar, usar "Beber Água" (10).
6. **GoalReached (ES, 15)** — centro, ok (até 18).

## Recomendações de termos

- **AppName**: recomendo localizar ("Lembrete de Água" / "Aviso de agua") em vez de manter "Water Reminder" em todos; o usuário encontra o app pelo nome no próprio idioma. **Evitar "Hidratação"/"Hidratación"**: é o nome do widget nativo Garmin de hidratação e geraria confusão na lista de apps.
- **Sequência de dias**: EN "Streak", PT "Sequência", ES "Racha" (termo usado em apps populares na América Latina e Espanha). A tela mostra rótulo + valor ("Sequência" / "5 dias"), por isso o rótulo não repete "dias" e não precisa de "atual".
- **Meta x objetivo (ES)**: usei "meta" em todo o espanhol por ser curto e entendido em toda a América Latina e na Espanha. Garmin ES usa "objetivo" em alguns lugares; trocar exigiria textos maiores ("¡Objetivo logrado!" = 18, no limite).
- **"Zerar hoje"** (PT) é o termo natural no Brasil; ES "Reiniciar hoy".

## Placeholders e plural (para o programador)

- Placeholders seguem o estilo `Lang.format`: `$1$`.
  ```
  var fmt = WatchUi.loadResource(n == 1 ? Rez.Strings.StreakDaysOne : Rez.Strings.StreakDaysMany);
  var txt = Lang.format(fmt, [n]);   // StreakDaysOne não tem placeholder; format devolve o texto igual
  ```
- Regra de plural nos três idiomas: `n == 1` → `StreakDaysOne`; qualquer outro valor (inclusive 0) → `StreakDaysMany` ("0 dias", "0 días", "0 days" estão corretos).
- `WeightGoalResult` e `AboutVersion` recebem a string já formatada (número com separador do idioma; versão como "1.0.0", sem trocar pontos).

## Formatação de números

| Idioma | Milhar | Decimal | Exemplos |
|---|---|---|---|
| EN | `,` | `.` | 2,500 ml · 1.2 L |
| PT | `.` | `,` | 2.500 ml · 1,2 L |
| ES | `.` | `,` | 2.500 ml · 1,2 L |

- ml sempre inteiro, com separador de milhar a partir de 1.000 (ex.: 950, 1.250, 2.500).
- L com 1 casa decimal (glance: "1,2 L / 2,5 L" em PT/ES, "1.2 L / 2.5 L" em EN).
- kg inteiro, sem separador (30–200).
- Unidade separada por espaço: "2.500 ml", "70 kg".
- Versão do app não é número: nunca aplicar a regra a "1.0.0".

**Pendência (decisão do comandante):** o Monkey C não expõe de forma simples o idioma ativo para escolher o separador. A solução mais barata é guardar os separadores no próprio resource, por idioma — sugiro adicionar duas chaves aos três arquivos: `NumThousandsSep` (EN `,` / PT `.` / ES `.`) e `NumDecimalSep` (EN `.` / PT `,` / ES `,`). Não adicionei porque os IDs desta etapa foram fixados junto com o designer.


## Decisões do comandante (pós-revisão do designer)
- Sem separador de milhar na Etapa 1; chaves NumThousandsSep/NumDecimalSep removidas.
- PT AddWaterTitle = "Beber água"; PT/ES OptSettings e SettingsTitle = "Ajustes" (título ≤ 12).
- AppName = "Water Reminder" nos três idiomas.

---

## Etapa 2 — strings novas

Fontes: specs 02, 03, 06, 07, 08, 09 em `docs/screens/` + ajuste do comandante (item Som removido, lembrete por notificação do sistema, teto = 100% da meta).
Contagem no pior caso, com placeholders substituídos (`$1$` de AddLimitResult = 3 dígitos; AnimGoalToday = 4 dígitos; ReminderBody = 4 + 4 dígitos). `!!` = no limite; `!` = atenção.

| id | EN | PT | ES | nº car. (EN/PT/ES) | limite | onde aparece |
|---|---|---|---|---|---|---|
| AddCustom | Custom | Personalizado | Personalizado | 6 / 13 / 13 | 14 | Adicionar água, último item |
| AddTitleReached | — | — | — | — | — | **Removida**: com teto = 100% o menu não abre no teto |
| AddCustomTitle | Amount | Quantidade | Cantidad | 6 / 10 / 8 | 12 | Picker, topo (17%) |
| AddLimitResult | $1$ ml left | Faltam $1$ ml | Faltan $1$ ml | 11 / 13 / 13 | 15 | Picker, base (81%), só se valor > espaço |
| AnimGoalTitle | Goal reached! | Meta batida! | ¡Meta lograda! | 13 / 12 / 14 | 14 | Animação meta, linha 1 (66%, SMALL) `!!` ES |
| AnimGoalToday | $1$ ml | $1$ ml hoje | $1$ ml hoy | 7 / 12 / 11 | 12 | Animação meta, linha 2 (77%, TINY) `!!` PT |
| AnimBestTitle | New record! | Novo recorde! | ¡Nuevo récord! | 11 / 13 / 14 | 14 | Animação recorde, linha 1 (66%, SMALL) `!!` ES |
| OptAchievements | Achievements | Conquistas | Logros | 12 / 10 / 6 | 12 | Item de Opções e título da 08 `!!` EN |
| AchCurrent | Current streak | Sequência atual | Racha actual | 14 / 15 / 12 | 15 | Conquistas, 26% `!!` PT |
| AchBest | Best streak | Melhor sequência | Mejor racha | 11 / 16 / 11 | 16 | Conquistas, 61% `!!` PT |
| UnitDayOne | day | dia | día | 3 / 3 / 3 | 5 | Conquistas, ao lado do número |
| UnitDayMany | days | dias | días | 4 / 4 / 4 | 5 | Idem |
| SetNotifications | Reminders | Lembretes | Alertas | 9 / 9 / 7 | 14 | Item de Ajustes |
| NotifStateOn | On | Ativados | Activadas | 2 / 8 / 9 | 18 | Sub-rótulo de SetNotifications |
| NotifStateOff | Off | Desativados | Desactivadas | 3 / 11 / 12 | 18 | Idem |
| SetVibrationSub | In the app | Dentro do app | En la app | 10 / 13 / 9 | 18 | Sub-rótulo de Vibração |
| SetResetStreak | Reset streak | Zerar dias | Borrar racha | 12 / 10 / 12 | 14 | Item de Ajustes `!` (ver casos) |
| ConfirmResetStreak | Reset current streak? | Zerar a sequência de dias? | ¿Borrar la racha actual? | 21 / 26 / 24 | 32 | Confirmation |
| SetVersion | Version | Versão | Versión | 7 / 6 / 7 | 14 | Item de Ajustes (sub-rótulo = versão crua) |
| NotifTitle | Reminders | Lembretes | Alertas | 9 / 9 / 7 | 12 | Título Menu2 Lembretes |
| NotifEnabled | Enabled | Ativados | Activadas | 7 / 8 / 9 | 14 | Item toggle |
| NotifMode | Schedule | Horário | Horario | 8 / 7 / 7 | 14 | Item |
| NotifModeStd | Default | Padrão | Estándar | 7 / 6 / 8 | 14 | Item e sub-rótulo |
| NotifModeCustom | Custom | Personalizado | Personalizado | 6 / 13 / 13 | 14 | Item e sub-rótulo |
| NotifStart | Start | Início | Inicio | 5 / 6 / 6 | 12 | Item e título do picker de hora |
| NotifEnd | End | Fim | Fin | 3 / 3 / 3 | 12 | Idem |
| NotifInterval | Interval | Intervalo | Intervalo | 8 / 9 / 9 | 14 | Item |
| ReminderTitle | Time to drink water | Hora de beber água | Hora de beber agua | 19 / 18 / 18 | ~20 | Notificação do sistema, título (`scope="background"`) `!` EN |
| ReminderBody | $1$ / $2$ ml | $1$ / $2$ ml | $1$ / $2$ ml | 14 ("6000 / 6000 ml") | — | Notificação, corpo (`scope="background"`) |
| UnitMin | min | min | min | 3 | 3 | Intervalo |
| UnitHour | h | h | h | 1 | 2 | Intervalo |
| TimeAm | AM | AM | AM | 2 | 2 | Picker de hora (12 h) |
| TimePm | PM | PM | PM | 2 | 2 | Idem |

Removidas do plano: `NotifSound` (item Som eliminado pelo comandante; nunca criada).
Removidas na Etapa 2: `SetAbout`, `AboutVersion` (trocadas por `SetVersion` + versão crua) e `AddTitleReached` (sem uso com teto 100%).

Nova (pedido do usuário): `SetAppSounds` = "App sounds" / "Sons do app" / "Sonidos" (10 / 11 / 7, item ≤ 14), toggle em Ajustes logo abaixo de Vibração, só nos aparelhos com `Caps.SOUNDS` (fr255, fr255m, fr265).

### Casos críticos (Etapa 2)

1. **SetResetStreak (PT)** — "Zerar sequência" tem 15 (> 14). Escolhido **"Zerar dias"** (10), paralelo a "Zerar hoje"; a confirmação "Zerar a sequência de dias?" desfaz qualquer dúvida. Alternativa descartada: "Nova sequência" (14, no limite, e soa como ação positiva, não destrutiva).
2. **AnimGoalToday (EN)** — "2500 ml today" tem 13 (> 12). EN fica só **"$1$ ml"**: o título já diz que é a meta do dia. PT "6000 ml hoje" fica em 12 (no limite; a corda a 77% no 260 px é ~184 px, folga real boa em TINY).
3. **AnimGoalTitle / AnimBestTitle (ES, 14)** — no limite. Fallback se truncar no simulador: "¡Logrado!" (9) e "¡Récord!" (8).
4. **AddTitleReached (ES, 12)** — no limite do título. Com o teto em 100%, total ≥ meta significa espaço = 0 e o menu não abre; a string pode ter ficado sem uso (verificar com o designer). Se continuar em uso e truncar: "¡Meta!".
5. **OptAchievements (EN, 12)** — no limite e com letras largas; serve também de título da 08 (largura máx. 56%, XTINY). Alternativa: "Records" (7).
6. **AchCurrent / AchBest (PT, 15/16)** — no limite. Alternativa: "Atual" / "Melhor" (a tela já mostra a chama e "dias").
7. **ReminderTitle (EN, 19)** — dentro de ~20; o título da notificação é do sistema e pode quebrar/truncar conforme o modelo. Alternativa: "Drink water" (11) / "Beba água" (9) / "Bebe agua" (9).

### Escolhas de texto (Etapa 2)

- **Animações**: exclamação curta, no tom das comemorações nativas Garmin (meta de passos, novo recorde pessoal). PT "Meta batida!" é a forma coloquial e comemorativa no Brasil; "Novo recorde!" / "¡Nuevo récord!" / "New record!" é o texto que o Garmin usa para recordes pessoais. A linha 2 dá o dado (total do dia ou "12 dias"), sem frase.
- **AddLimitResult**: com o teto em 100%, o espaço restante é exatamente o que falta para a meta. "Faltam 225 ml" / "Faltan 225 ml" / "225 ml left" é mais claro que "Limite: 225 ml".
- **Lembretes em ES = "Alertas"** (termo Garmin ES: "Alerta de movimiento"; "Recordatorios" tem 13 e não cabe no título). Gênero feminino: "Activadas"/"Desactivadas". PT masculino: "Lembretes" → "Ativados"/"Desativados" (verbo "ativar", como o Garmin PT-BR).
- **NotifModeStd ES = "Estándar"** em vez de "Predeterminado" (14, no limite).
- **AddCustom e NotifModeCustom** têm o mesmo texto nos três idiomas; mantidos como chaves separadas porque as specs usam os dois IDs. O programador pode unificar se quiser (economia mínima).
- **ReminderBody** usa números sem separador de milhar, como a principal ("1250 / 2500 ml"). Strings `ReminderTitle`/`ReminderBody` com `scope="background"` para ficarem disponíveis no background.

---

## Etapas 3 e 4 — strings novas, alteradas e programadas para remoção

Fontes: specs 01–03 e 06–11 em `docs/screens/`, decisões do usuário após a revisão do beta crítico e respostas do comandante (CLAUDE.md).
Contagem no pior caso, com placeholders substituídos pelo valor mais longo indicado. `!!` = no limite; `!` = atenção.

### Escopo (SDK 9.3, `Core_Topics/Resources.html`)
> "All background scoped resources will be available to the glance and foreground application. All glance scoped resources will be available to the foreground application, but not to the background service."

Portanto: string usada pelo background **e** pelo glance leva só `scope="background"` (`UnitMl`, `UnitOz`). Só glance: `scope="glance"` (`AppName`, `UnitL`, `DecimalSep`). O mesmo `scope` está nos três arquivos.

### Frase única de "meta atingida" (item do beta crítico)

| EN | PT | ES |
|---|---|---|
| Goal reached! | Meta atingida! | ¡Meta lograda! |

- Aplicada em `GoalReached` e também em `AnimGoalTitle` (que sai do código, mas enquanto existir diz a mesma coisa). Não há outra string que fale de meta atingida.
- PT: "Meta atingida!" é a forma usada pelo Garmin PT-BR (metas de passos/atividade); "Meta batida!" saiu. ES: "¡Meta cumplida!" (15) passava do limite de 14; ficou "¡Meta lograda!" (14), que já era o texto da animação.

### Novas e alteradas

| id | status | EN | PT | ES | nº car. (EN/PT/ES) | limite | onde aparece / escopo |
|---|---|---|---|---|---|---|---|
| UndoHint | nova | BACK to undo | BACK desfaz | BACK deshace | 12 / 11 / 12 | 12 | Principal y=82%, XTINY, durante o aviso de 2 s `!!` EN/ES |
| HintHold | nova | Hold: +$1$ | Segure: +$1$ | Mantén: +$1$ | 14 / 16 / 16 (`$1$`="1500 ml") | 14 TINY / 17 XTINY | Principal y=71% (1ª abertura) e rodapé do menu Adicionar `!!` PT/ES |
| AddFavSub | nova | Favorite | Favorita | Favorita | 8 / 8 / 8 | 18 | Sub-rótulo do item 1 de Adicionar |
| AddUndo | nova | Undo | Desfazer | Deshacer | 4 / 8 / 8 | 14 | Último item de Adicionar |
| OptGoal | nova | Goal | Meta | Meta | 4 / 4 / 4 | 12 | Item de Opções e título do submenu Meta |
| GoalByWeight | nova | By weight | Por peso | Por peso | 9 / 8 / 8 | 14 | Submenu Meta |
| GoalManual | nova | Manual | Manual | Manual | 6 / 6 / 6 | 14 | Submenu Meta |
| AchBestLine | nova | Best: $1$ | Melhor: $1$ | Mejor: $1$ | 14 / 16 / 15 (`$1$`="999 dias") | 18 | Conquistas y=38%, TINY |
| WeekdayLetters | nova | SMTWTFS | DSTQQSS | DLMXJVS | 7 / 7 / 7 | exatamente 7 | Conquistas, letras do gráfico (y=78%) |
| SetBottle | nova | My bottle | Minha garrafa | Mi botella | 9 / 13 / 10 | 14 | Item de Ajustes `!` PT |
| BottleTitle | nova | Bottle | Garrafa | Botella | 6 / 7 / 7 | 12 | Picker da garrafa, título y=17% |
| SetSmartGoal | nova (Etapa 4) | Smart goal | Meta dinâmica | Meta dinámica | 10 / 13 / 13 | 14 | Item de Ajustes (toggle) |
| SetSmartGoalSub | nova (Etapa 4) | Adds after workout | Soma após treinos | Suma tras entrenar | 18 / 17 / 18 | 18 | Sub-rótulo do toggle `!!` EN/ES |
| PostWorkoutTitle | nova (Etapa 4) | Log workout water? | Bebeu no treino? | ¿Bebiste entrenando? | 18 / 16 / 20 | 20 | Título da notificação pós-treino, `scope="background"` `!!` ES |
| UnitOz | nova | oz | oz | oz | 2 | 3 | Todas as telas, glance, notificação — `scope="background"` |
| UnitLb | nova | lb | lb | lb | 2 | 3 | Meta por peso (04), submenu Meta (03) |
| UnitL | nova | L | L | L | 1 | 2 | Glance — `scope="glance"` |
| DecimalSep | nova | `.` | `,` | `,` | 1 | exatamente 1 | Glance (litros) — `scope="glance"` |
| GoalReached | alterada (texto e uso) | Goal reached! | Meta atingida! | ¡Meta lograda! | 13 / 14 / 14 | 14 | Só na animação de meta (07), y=66%, SMALL `!!` PT/ES |
| AnimGoalToday | alterada | $1$ today | $1$ hoje | $1$ hoy | 14 / 13 / 12 (`$1$`="99999 ml") | 14 | Animação de meta, linha 2, y=77% TINY `!!` EN |
| WeightGoalResult | alterada | Goal: $1$ | Meta: $1$ | Meta: $1$ | 13 / 13 / 13 (`$1$`="6000 ml") | 15 | Meta por peso, y=81% |
| ReminderBody | alterada | $1$ / $2$ $3$ | $1$ / $2$ $3$ | $1$ / $2$ $3$ | 15 ("99999 / 6000 ml") | 20 | Corpo das notificações, `scope="background"`; `$3$` = `UnitMl`/`UnitOz` |
| UnitMl | alterada (escopo) | ml | ml | ml | 2 | — | Agora `scope="background"` (notificação + glance) |
| AppName | alterada (escopo) | Water Reminder | Water Reminder | Water Reminder | 14 | 14 | Título do glance — `scope="glance"` |

### Programadas para remoção (marcadas `[REMOVE]` nos XML; o programador apaga quando o código deixar de usar)

| id | motivo | substituída por |
|---|---|---|
| Added500 | aviso montado por concatenação | `"+" + N + " " + unidade` |
| AddLimitResult | sem teto | — |
| AnimGoalTitle | frase única de meta | `GoalReached` |
| OptGoalWeight | menu Meta | `OptGoal` + `GoalByWeight` |
| OptGoalManual | menu Meta | `GoalManual` |
| AchCurrent | Conquistas em uma tela | chama + número em STREAK |
| AchBest | idem | `AchBestLine` |
| SetResetStreak | "Zerar sequência" sai dos Ajustes (decisão do usuário) | — |
| ConfirmResetStreak | idem | — |

`AddTitleReached` nunca chegou aos XML (já removida na Etapa 2).

### WeekdayLetters: dia inicial (para o programador)
- Começa no **domingo**. Índice = `Gregorian.info(momento, Time.FORMAT_SHORT).day_of_week - 1` (no `FORMAT_SHORT`, `day_of_week` é número, 1 = domingo … 7 = sábado).
- `letters.substring(i, i + 1)`. Os três idiomas seguem a mesma ordem: EN S M T W T F S · PT D S T Q Q S S · ES D L M X J V S (X = miércoles, convenção ES para não repetir M).
- O gráfico mostra os 7 dias terminando em hoje (spec 08), então a ordem da string não depende de qual dia o relógio considera o início da semana.

### Números decimais
- `DecimalSep`: EN ".", PT ",", ES ",". Só o glance usa (litros com 1 casa: "1,2 / 2,5 L", "1.2 / 2.5 L"), montado por concatenação (inteiro + `DecimalSep` + 1 dígito), sem `format("%.1f")`.
- Separador de milhar continua **sem uso** (ml/oz sem separador, como na Etapa 1). Não há chave para ele.
- oz/lb sempre inteiros; versão "1.0.0" nunca passa pela regra decimal.

### Casos críticos (Etapas 3–4)

1. **HintHold (PT/ES, 16 com "1500 ml")** — passa dos 14 em TINY; cabe nos 17 com o fallback XTINY previsto na spec. Com a garrafa padrão ("+500 ml") fica em 15. Se nem o XTINY couber no simulador fr255: PT "Segure +$1$" (15), ES "Mantén +$1$" (15) — sem os dois-pontos, menos claro.
2. **GoalReached (PT/ES, 14)** — no limite em SMALL a 66%. Pela corda (raio útil 0,89r; a 66% do 260 px a corda é ~216 px) há folga real. Fallback se truncar: "Meta batida!" (12) / "¡Logrado!" (9); se mudar, mudar no app inteiro (frase única).
3. **UndoHint (EN/ES, 12)** — no limite, XTINY com largura máx. 52% (~135 px). "BACK" é o rótulo físico dos Forerunner; no vívoactive o botão de baixo não tem nome impresso, mas o toque na faixa também desfaz. Alternativa se o beta achar confuso: "Undo?" / "Desfazer?" / "¿Deshacer?" (5 / 9 / 10).
4. **AnimGoalToday (EN, 14 com "99999 ml today")** — só no extremo de `TOTAL_MAX`; caso real ("2500 ml today") = 13. Fallback XTINY já previsto.
5. **SetSmartGoalSub (EN/ES, 18)** — no limite do sub-rótulo. Alternativas: "After workouts" (14) / "Sube al entrenar" (16).
6. **PostWorkoutTitle (ES, 20)** — no limite conservador do título do sistema. EN: o "Drink in workout?" da spec não é idiomático e "Drank during workout?" tem 21; escolhido "Log workout water?" (18), que combina com o botão "+500 ml". Alternativa ES: "¿Tomaste agua?" (14).
7. **SetBottle (PT, 13)** — dentro dos 14, mas "Minha garrafa" tem "M" e "g" largos. Alternativa: "Garrafa" (7).

---

## Ajustes pré-Etapa 5 (v0.5.0) — strings novas

Fonte: CLAUDE.md, "Ajustes pré-Etapa 5". Nenhuma tem `scope` (só o app usa; glance e background não leem estes textos). Nenhuma tem placeholder.

| id | EN | PT | ES | nº car. (EN/PT/ES) | limite | onde aparece |
|---|---|---|---|---|---|---|
| SetUnits | Units | Unidades | Unidades | 5 / 8 / 8 | 14 | Item de Ajustes (sub-rótulo = opção ativa: UnitsAuto/UnitsMetric/UnitsImperial) |
| UnitsTitle | Units | Unidades | Unidades | 5 / 8 / 8 | 12 | Título do Menu2 Unidades (topo) |
| UnitsAuto | Automatic | Automático | Automático | 9 / 10 / 10 | 14 | Item (padrão; segue o relógio) |
| UnitsMetric | Metric | Métrico | Métrico | 6 / 7 / 7 | 14 | Item |
| UnitsMetricSub | ml, kg | ml, kg | ml, kg | 6 | 18 | Sub-rótulo de UnitsMetric |
| UnitsImperial | Imperial | Imperial | Imperial | 8 / 8 / 8 | 14 | Item |
| UnitsImperialSub | oz, lb | oz, lb | oz, lb | 6 | 18 | Sub-rótulo de UnitsImperial |
| AchWeekTitle | Last 7 days | 7 dias | 7 días | 11 / 6 / 6 | 12 | Conquistas, página 2 (gráfico), título no topo `!` EN |

### Escolhas
- **Automático** é o termo que o Garmin usa nas próprias configurações (ex.: brilho, backlight, "Auto"). "Do relógio" (10) foi descartado: no Menu2 sem contexto pode soar como origem dos dados, não como "seguir o ajuste do sistema". Sugestão ao programador: o sub-rótulo de UnitsAuto pode mostrar o resultado atual (`UnitsMetricSub`/`UnitsImperialSub`), reaproveitando as chaves sem custo extra.
- **Imperial** em vez de "Statute": o Garmin EN (EUA) usa "Statute" nas unidades de distância, mas o termo é pouco conhecido fora dos EUA e quase só aplica a milhas; "Imperial" é entendido em EN/PT/ES e o sub-rótulo "oz, lb" desfaz qualquer dúvida. Mesmo texto nos 3 idiomas.
- **Métrico / Imperial** no masculino (PT/ES) concordam com "sistema", forma usada pelo Garmin PT-BR/ES.
- **AchWeekTitle**: o gráfico mostra os 7 dias terminando hoje (não a semana do calendário), então "This week"/"Semana" seria impreciso. PT "Últimos 7 dias" e ES "Últimos 7 días" têm 14 (> 12); ficou "7 dias"/"7 días", forma usada nos resumos do Garmin. EN "Last 7 days" (11) cabe.

### Casos críticos
1. **AchWeekTitle (EN, 11)** — perto do limite de 12 no topo. Fallback: "7 days" (6), igual a PT/ES.
2. **UnitsAuto (PT/ES, 10)** — folga boa nos 14. Se o item tiver sub-rótulo, continua cabendo.

---

## v0.6.0 — Conquistas PRO, resumo noturno, ritmo e glance

Fontes: CLAUDE.md ("Conquistas PRO e resumo noturno — v0.6.0") e specs 07, 08, 09, 10 (a 01 não tem strings novas).
Contagem no pior caso, placeholders substituídos (valor indicado). `!!` = no limite; `!` = atenção.

### Escopo (SDK 9.3, `Core_Topics/Resources.html`, conferido)
> "All background scoped resources will be available to the glance and foreground application. All glance scoped resources will be available to the foreground application, but not to the background service."

- `StreakDaysMany` → `scope="background"` (app + `$2$` da noturna de recorde; cobre também o glance, se um dia precisar).
- `TimeAm` / `TimePm` → `scope="glance"` (app + glance; o background não usa hora).
- `StreakDaysOne` continua sem escopo: a noturna de recorde só sai com `rec ≥ 2`, sempre plural.
- Noturnas → `background`; `GlanceNext` → `glance`; demais novas sem escopo (só app).

### Tabela

| id | EN | PT | ES | nº car. EN/PT/ES (pior caso) | limite | onde aparece / escopo |
|---|---|---|---|---|---|---|
| AchNearOne | Beat it today! | Supere hoje! | ¡Supéralo hoy! | 14 / 12 / 14 | 17 | Conquistas p.1, y=79%, XTINY/TINY, logo abaixo de "Melhor: N dias" |
| AchNearMany | Record in $1$ days | Recorde em $1$ dias | Récord en $1$ días | 16 / 17 / 16 (`$1$`=3) | 17 | Idem `!!` PT |
| AchToday | Today | Hoje | Hoy | 5 / 4 / 3 | 10 | p.2, y=14%, data da barra selecionada |
| DateDM | $2$/$1$ | $1$/$2$ | $1$/$2$ | 5 ("12/12") | 5 | p.2 y=14%; dentro de AchBestDayVal (p.5) |
| AchNoData | No data | Sem dados | Sin datos | 7 / 9 / 9 | 9 | p.2 y=23% e valores da p.5 `!!` PT/ES |
| AchMonthTitle | Last 30 days | 30 dias | 30 días | 12 / 7 / 7 | 12 | p.3, título y=14% `!!` EN |
| AchMedalsTitle | Milestones | Marcos | Hitos | 10 / 6 / 5 | 12 | p.4, título y=14% |
| AchStatsTitle | Stats | Estatísticas | Estadísticas | 5 / 12 / 12 | 12 | p.5, título y=14% `!!` PT/ES |
| AchStatAvg | 7-day avg | Média 7 dias | Media 7 días | 9 / 12 / 12 | 12 | p.5, rótulo esq., y=29% `!!` PT/ES |
| AchStatTotal | Lifetime | Total bebido | Total bebido | 8 / 12 / 12 | 12 | p.5, rótulo esq., y=41% `!!` PT/ES |
| AchStatGoal | Goal reached | Dias na meta | Meta lograda | 12 / 12 / 12 | 12 | p.5, rótulo esq., y=53% `!!` |
| AchGoalDaysVal | $1$ of $2$ | $1$ de $2$ | $1$ de $2$ | 8 ("30 de 30") | 8 | p.5, valor dir., y=53% `!!` |
| AchStatBest | Best day | Melhor dia | Mejor día | 8 / 10 / 9 | 18 | p.5, y=65%, XTINY |
| AchBestDayVal | $1$ on $2$ | $1$ em $2$ | $1$ el $2$ | 16 ("3381 oz on 12/12"); métrico 15 ("12,3 L em 12/12") | 16 | p.5, y=75%, TINY→XTINY `!!` |
| AnimMedalTitle | New milestone! | Novo marco! | ¡Nuevo hito! | 14 / 11 / 12 | 14 | Animação de marco (07-C), y=66%, SMALL `!!` EN |
| NotifPace | Pace mode | Por ritmo | Por ritmo | 9 / 9 / 9 | 14 | Menu Lembretes, item 2 (toggle) |
| NotifPaceSub | Only if behind | Só fora do ritmo | Solo si te atrasas | 14 / 16 / 18 | 18 | Sub-rótulo fixo do item 2 `!!` ES |
| NightRecordTitle | Record in sight! | Recorde à vista! | ¡Récord a la vista! | 16 / 16 / 19 | 20 | Noturna de recorde, título — `background` `!` ES |
| NightRecordBody | $1$ to reach $2$ | Faltam $1$ para $2$ | Faltan $1$ para $2$ | 25 / 28 / 28 ("6000 ml", "365 dias") | 28 | Noturna de recorde, corpo — `background` `!!` PT/ES |
| NightTitle | Final stretch! | Reta final! | ¡Recta final! | 14 / 11 / 13 | 20 | Noturna comum, título — `background` |
| NightBody | $1$ to reach your goal | Faltam $1$ para a meta | Faltan $1$ para la meta | 26 / 26 / 27 ("6000 ml") | 28 | Noturna comum, corpo — `background` `!` |
| GlanceNext | Next: $1$ | Próximo: $1$ | Próxima: $1$ | 14 / 17 / 17 ("10:30 PM"); 24 h: 11 / 14 / 14 | 17 | Glance, y=85%, XTINY, após o traço — `glance` `!!` PT/ES em 12 h |
| StreakDaysMany | $1$ days | $1$ dias | $1$ días | 8 | 12 | alterada: `scope="background"` |
| TimeAm / TimePm | AM / PM | AM / PM | AM / PM | 2 | 2 | alteradas: `scope="glance"` |

Casos reais (não o extremo): "Recorde em 3 dias" 17, "Faltam 750 ml para 8 dias" 25, "Faltam 750 ml para a meta" 25, "3,4 L em 12/12" 14, "Próximo: 14:00" 14.

### Para o programador

- **DateDM**: passar **sempre** `[dia, mês]`, inteiros sem zero à esquerda: `Lang.format(fmt, [info.day, info.month])` (com `Gregorian.info(m, Time.FORMAT_SHORT)`, `month` é número). A ordem de exibição fica no resource: EN `$2$/$1$` (mês/dia, padrão EUA, como o Garmin em inglês), PT/ES `$1$/$2$` (dia/mês). O código nunca troca a ordem.
- **AchBestDayVal**: `$1$` = volume já formatado com unidade ("3,4 L" / "115 oz"), `$2$` = resultado de `DateDM`.
- **AchGoalDaysVal**: `$1$` = dias com meta, `$2$` = dias com dado.
- **AchNearMany**: `$1$` = 2 ou 3 (sempre plural). N = 1 usa `AchNearOne`, sem número.
- **NightRecordBody**: `$1$` = falta com unidade ("750 ml" / "26 oz", oz arredondado para cima), `$2$` = `StreakDaysMany` já formatado com `rec`. **NightBody**: `$1$` = falta com unidade.
- **GlanceNext**: `$1$` = hora pronta ("14:00" ou "10:30 PM" com `TimeAm`/`TimePm`). Se não couber em 88% do glance, desenhar só a hora (spec 10).
- Números sem separador de milhar ("6000 ml"); litros com `DecimalSep` + 1 dígito ("3,4 L" / "3.4 L").

### Escolhas de texto

- **Noturna, tom**: nada de cobrança ("Você ainda não…"). Títulos curtos e positivos: "Reta final!" / "¡Recta final!" / "Final stretch!" (é verdade a qualquer hora da janela noturna, sem prometer "quase lá" a quem está longe da meta) e "Recorde à vista!" para a variante de recorde. O corpo dá o dado objetivo: "Faltam 750 ml para a meta" / "Faltam 750 ml para 8 dias". Troquei "Meta de hoje" (sugestão da spec) por "Reta final!": a meta já aparece no corpo e o título passa a motivar.
- **EN "to reach"**: "750 ml to reach 8 days" e "750 ml to reach your goal" (mesmo padrão nas duas variantes). "left for 8 days" soava como "durante 8 dias".
- **AchNearOne**: "Recorde hoje!" (sugestão da spec) pode ser lido como "você fez um recorde hoje". "Supere hoje!" / "¡Supéralo hoy!" / "Beat it today!" se apoia na linha "Melhor: 14 dias" logo acima e é um convite claro.
- **AchStatGoal**: a frase única de meta atingida ("Meta atingida!" / "¡Meta lograda!" / "Goal reached!") foi mantida. EN "Goal reached" e ES "Meta lograda" usam a mesma frase sem exclamação; PT "Meta atingida" tem 13 (> 12), por isso **"Dias na meta"** (12), que não cria outra forma de dizer "meta atingida" ("Meta batida" foi abolida).
- **AchStatTotal EN = "Lifetime"**: termo das estatísticas totais do Garmin em inglês ("Lifetime totals"); "Total drunk" é ambíguo em inglês. PT/ES "Total bebido".
- **NotifPaceSub**: neutro em gênero. PT "Só se atrasado" (masculino) → "Só fora do ritmo"; ES "Solo si vas atrás" (pouco idiomático) → "Solo si te atrasas".
- **GlanceNext ES = "Próxima"**: concorda com "Alertas" (feminino), nome dos lembretes em ES. PT "Próximo" concorda com "lembrete".
- **AchMonthTitle EN = "Last 30 days"**, paralelo a "Last 7 days" da página anterior. PT/ES "30 dias"/"30 días", paralelo a "7 dias"/"7 días".
- **AchMedalsTitle ES = "Hitos"** (marco = hito); "Logros" já é o nome da tela inteira.

### Casos críticos (v0.6.0)

1. **NightRecordBody (PT/ES, 28 com "6000 ml" e "365 dias")** — no limite; só no extremo (365 dias de sequência + 6 L faltando às 21h). Caso real 25. O sistema quebra o corpo em 2 linhas; validar no fr255 real. Fallback: "Mais $1$: $2$!" (PT 21 / ES "Otros $1$: $2$!" 22 / EN "$1$ more: $2$!" 21).
2. **AchStatAvg / AchStatTotal / AchStatGoal (12)** — no limite do rótulo, mas o que vale é rótulo + 3% + valor ≤ 74% (regra da spec: valor e depois rótulo descem para XTINY, nunca truncar). Pior par: "Dias na meta" + "30 de 30" (20 car.) e "Média 7 dias" + "Sem dados" (21). Fallback de rótulo: "Média" / "Total" / "Na meta" (PT), "Media" / "Total" / "Logradas" (ES), "Average" / "Total" / "Goal met" (EN).
3. **AchStatsTitle (PT/ES, 12)** — "Estatísticas" é o termo Garmin; título com 50% de largura em XTINY. Fallback: "Resumo" / "Resumen" (6/7).
4. **AchBestDayVal (16)** — "3381 oz on 12/12" é o extremo (`TOTAL_MAX`); métrico 15. **Atenção**: com 99999 ml o arredondamento dá "100,0 L" → 17. Sugestão: ≥ 100 L mostrar inteiro ("100 L", mesma regra do total bebido na spec 08), voltando a 15.
5. **GlanceNext (PT/ES, 17 em 12 h)** — no limite só com relógio em 12 h ("Próximo: 10:30 PM"); em 24 h 14. Fallback da spec: só a hora.
6. **AnimMedalTitle (EN, 14)** — no limite em SMALL a 66% (mesma folga de GoalReached). Fallback: "Milestone!" (10).
7. **AchMonthTitle (EN, 12)** — fallback "30 days" (7).
8. **NotifPaceSub (ES, 18)** — no limite do sub-rótulo. Fallback: "Si vas atrasado" (15, masculino) ou "Solo con atraso" (15).
9. **Concordância "Faltam 1 oz"** — só se faltar exatamente 1 (ml ou oz); raro e aceito (o mesmo vale para "Faltan"). Não vale uma string a mais.
10. **DateDM em inglês** — o EN é também o idioma de fallback (alemão, francês etc. usam dia/mês). Escolhido mês/dia por ser o padrão do Garmin em inglês; o risco de leitura errada é baixo porque "Hoje"/"Today" cobre o dia atual e o contexto é sempre um dos últimos 30 dias.


## Correções v0.6.0 (decisões do comandante)

| id | EN | PT | ES | Observação |
|---|---|---|---|---|
| NightRecordBody | $1$ left: $2$-day record | $1$ p/ recorde: $2$ dias | $1$ p/ récord: $2$ días | `$2$` passa a ser **o número** da sequência (não mais `StreakDaysMany`). Pior caso ("7500 ml", 365): EN 28, PT 28, ES 27. A sugestão "p/ recorde de $2$ dias" daria 30 no pior caso; trocado "de" por ":" para caber em 28 |
| AchMedalsTitle | Milestones | Medalhas | Medallas | |
| AnimMedalTitle | New milestone! | Nova medalha! | ¡Nueva medalla! | ES 15 (> 14): cai para TINY pelo `drawFit` se não couber em SMALL |
| NotifPaceSub | Only if behind | Só se atrasado | Solo si te atrasas | |
| AchNearOne | Beat it today! | Bata o recorde! | ¡Supéralo hoy! | PT 15 (≤ 17) |
| AchStatGoal | Goal 30 days | Meta 30 dias | Meta 30 días | 12 |
| GlancePace | On pace | No ritmo | Al día | **nova**, `scope="glance"`; linha de estado do glance |
| StreakDaysMany | — | — | — | perde o `scope="background"` (a noturna não usa mais) |

---

## Alemão, francês e italiano (DE/FR/IT) — 2026-12-09

Arquivos novos: `resources-deu/`, `resources-fre/`, `resources-ita/` (`strings/strings.xml`), com as 97 chaves, na mesma ordem, com os mesmos 16 atributos `scope` e os mesmos placeholders dos arquivos EN/PT/ES. O `manifest.xml` não foi alterado.

**Novo pior caso de tela: Forerunner 255s, 218×218 px** (84% do 260). Os limites em caracteres continuam os mesmos (título de menu ≤ 12, item ≤ 14, Confirmation ≤ 32, e os limites por chave das tabelas acima), mas no 218 eles têm menos folga real: tudo que está marcado com `!!` precisa ser conferido no simulador fr255s nos três idiomas.

Como o código desenha (conferido em `MainView`, `AchievementsView`, `GoalPickerView`): `Ui.drawFit` desce a fonte até a menor que couber e **não corta o texto**. Se nem a menor couber, o texto passa da largura (pode encostar no anel). Por isso, o que importa de verdade é a largura em pixels na menor fonte, e não só o número de caracteres.

### Termos nativos Garmin usados

| Conceito | DE | FR | IT |
|---|---|---|---|
| Meta / objetivo | Ziel (Tagesziel) | Objectif | Obiettivo |
| Sequência (streak) | Serie | Série | Serie |
| Treino | Training | entraînement / effort / séance | allenamento / sport |
| Lembretes | Erinnerungen | Rappels | Promemoria |
| Não perturbe | Nicht stören | Ne pas déranger | Non disturbare |
| Horário de sono | Schlafenszeit | heures de sommeil | orario del sonno |
| Glance | Übersicht (Glance) | résumé (glance) | riepilogo (glance) |
| Mostrador | Zifferblatt | cadran | quadrante |
| Ajustes | Einstellungen | Paramètres | Impostazioni |
| Desfazer | Rückgängig | Annuler | Annulla |
| Garrafa | Flasche | gourde | borraccia |
| Personalizado | Benutzerdef. | Personnalisé | Personalizzato |

O nome Garmin de "glance" em DE/FR/IT (Übersicht / résumé / riepilogo) vem dos manuais em cada idioma e deve ser confirmado num relógio real nesse idioma. Por isso, a página da loja sempre mostra "(Glance)" ao lado.

### Tabela

Contagem no pior caso, com os placeholders já substituídos (mesmos valores das seções anteriores). `!!` = no limite ou acima; `!` = atenção.

| id | EN | DE | FR | IT | nº car. DE/FR/IT | limite | onde aparece |
|---|---|---|---|---|---|---|---|
| AppName | Water Reminder | Water Reminder | Water Reminder | Water Reminder | 14 | 14 | Lista de apps, título do glance |
| MainOfGoal | of goal | vom Ziel | de l'objectif | dell'obiettivo | linha "140% …": 13 / 18 / 19 | ~18 | Principal y=71%, TINY, 72% da largura `!` FR `!!` IT |
| StreakLabel | Streak | Serie | Série | Serie | 5 / 5 / 5 | 12 | Principal y=19%, XTINY |
| StreakDaysOne | 1 day | 1 Tag | 1 jour | 1 giorno | 5 / 6 / 8 | 12 | Principal y=29% |
| StreakDaysMany | $1$ days | $1$ Tage | $1$ jours | $1$ giorni | 8 / 9 / 10 (999) | 12 | Idem |
| GoalReached | Goal reached! | Ziel erreicht! | Objectif atteint! | Obiettivo raggiunto! | 14 / 17 / 20 | 14 | Animação da meta y=66%, SMALL, 78% `!!` |
| HintMore | More | Mehr | Plus | Altro | 4 / 4 / 5 | 12 | Principal, base (82%) |
| UndoHint | BACK to undo | BACK löscht | BACK annule | BACK annulla | 11 / 11 / 12 | 12 | Principal y=82%, XTINY, 58% (aparelhos sem toque) `!` IT |
| UndoHintTouch | Tap to undo | Tippen: löschen | Toucher : annuler | Tocca: annulla | 15 / 17 / 14 | 17 | Idem (aparelhos com toque) `!!` FR |
| UndoHintMenu | Undo in menu | Rückgängig: Menü | Annuler : menu | Annulla: menu | 16 / 14 / 13 | 17 | Idem (após ação da notificação) `!` DE |
| HintHold | Hold: +$1$ | Halten: +$1$ | Maintenir +$1$ | Tieni: +$1$ | 16 / 18 / 15 ("1500 ml") | 17 XTINY | Principal y=71% e rodapé de Adicionar `!!` FR |
| AddWaterTitle | Add water | Trinken | Ajout d'eau | Bere acqua | 7 / 11 / 10 | 12 | Título do Menu2 |
| AddFavSub | Favorite | Favorit | Favorite | Preferita | 7 / 8 / 9 | 18 | Sub-rótulo |
| AddCustom | Custom | Eigene Menge | Personnalisé | Personalizza | 12 / 12 / 12 | 14 | Item |
| AddCustomTitle | Amount | Menge | Quantité | Quantità | 5 / 8 / 8 | 12 | Picker, topo |
| AddUndo | Undo | Rückgängig | Annuler | Annulla | 10 / 7 / 7 | 14 | Item |
| AnimGoalToday | $1$ today | $1$ heute | Bu : $1$ | $1$ oggi | 14 / 13 / 13 ("99999 ml") | 14 | Animação, linha 2, TINY `!!` DE |
| AnimBestTitle | New record! | Neuer Rekord! | Record battu! | Nuovo record! | 13 / 13 / 13 | 14 | Animação, linha 1 |
| AnimMedalTitle | New milestone! | Neue Medaille! | Une médaille! | Nuova medaglia! | 14 / 13 / 15 | 14 | Animação, linha 1 `!!` DE/IT |
| OptionsTitle | Options | Optionen | Options | Opzioni | 8 / 7 / 7 | 12 | Título do Menu2 |
| OptGoal | Goal | Ziel | Objectif | Obiettivo | 4 / 8 / 9 | 12 | Item e título do submenu |
| GoalByWeight | By weight | Nach Gewicht | Par poids | Dal peso | 12 / 9 / 8 | 14 | Submenu Meta |
| GoalManual | Manual | Manuell | Manuel | Manuale | 7 / 6 / 7 | 14 | Submenu Meta |
| OptAchievements | Achievements | Erfolge | Réussites | Traguardi | 7 / 9 / 9 | 12 | Item de Opções |
| OptSettings | Settings | Einstellungen | Paramètres | Impostazioni | 13 / 10 / 12 | 14 | Item de Opções `!` DE |
| AchBestLine | Best: $1$ | Rekord: $1$ | Record : $1$ | Record: $1$ | 16 / 18 / 18 ("999 …") | 18 | Conquistas p.1 y=69%, TINY, 75% `!!` FR/IT |
| WeekdayLetters | SMTWTFS | SMDMDFS | DLMMJVS | DLMMGVS | 7 | exatamente 7 | Gráfico (domingo primeiro) |
| UnitDayOne | day | Tag | jour | giorno | 3 / 4 / 6 | 5 | p.1 sob o número (SMALL, 60%) `!` IT |
| UnitDayMany | days | Tage | jours | giorni | 4 / 5 / 6 | 5 | Idem + rótulo das medalhas (XTINY, 24–26%) `!` IT |
| AchWeekTitle | Last 7 days | 7 Tage | 7 jours | 7 giorni | 6 / 7 / 8 | 12 | p.2, título |
| AchNearOne | Beat it today! | Heute knacken! | Record ce soir! | Record stasera! | 14 / 15 / 15 | 17 | p.1 y=79% |
| AchNearMany | Record in $1$ days | Noch $1$ Tage | Encore $1$ jours | Ancora $1$ giorni | 11 / 14 / 15 | 17 | Idem |
| AchToday | Today | Heute | Auj. | Oggi | 5 / 4 / 4 | 10 | p.2 y=14% |
| DateDM | $2$/$1$ | $1$.$2$ | $1$/$2$ | $1$/$2$ | 5 ("12.12" / "12/12") | 5 | p.2 e dentro de AchBestDayVal |
| AchNoData | No data | Keine Daten | Sans données | Nessun dato | 11 / 12 / 11 | 9 (ver caso 6) | p.2 y=23% e valores da p.5 `!!` |
| AchMonthTitle | Last 30 days | 30 Tage | 30 jours | 30 giorni | 7 / 8 / 9 | 12 | p.3, título |
| AchMedalsTitle | Milestones | Medaillen | Médailles | Medaglie | 9 / 9 / 8 | 12 | p.4, título |
| AchStatsTitle | Stats | Statistiken | Statistiques | Statistiche | 11 / 12 / 11 | 12 | p.5, título (XTINY, 50%) `!!` FR |
| AchStatAvg | 7-day avg | Ø 7 Tage | Moy. 7 j | Media 7 gg | 8 / 8 / 10 | 12 | p.5, rótulo da linha 1 |
| AchStatTotal | Lifetime | Gesamt | Total bu | Totale | 6 / 8 / 6 | 12 | p.5, rótulo da linha 2 |
| AchStatGoal | Goal 30 days | Zieltage | Objectif | Obiettivo | 8 / 8 / 9 | 12 | p.5, rótulo da linha 3 |
| AchGoalDaysVal | $1$ of $2$ | $1$ von $2$ | $1$ sur $2$ | $1$ su $2$ | 9 / 9 / 8 ("30 … 30") | 8 | p.5, valor da linha 3 `!` DE/FR |
| AchStatBest | Best day | Bester Tag | Meilleur jour | Miglior giorno | 10 / 13 / 14 | 18 | p.5 y=65% |
| AchBestDayVal | $1$ on $2$ | $1$ am $2$ | $1$ le $2$ | $1$ il $2$ | 16 / 16 / 16 (oz); 15 (métrico) | 16 | p.5 y=75% `!!` |
| WeightTitle | Weight | Gewicht | Poids | Peso | 7 / 5 / 4 | 12 | Picker, topo |
| WeightGoalResult | Goal: $1$ | Ziel: $1$ | Obj. : $1$ | Obiett.: $1$ | 13 / 14 / 16 ("6000 ml") | 15 | Picker y=81%, SMALL, 66% `!!` IT |
| ManualGoalTitle | Daily goal | Tagesziel | Objectif | Obiettivo | 9 / 8 / 9 | 12 | Picker, topo |
| SettingsTitle | Settings | Einstell. | Paramètres | Impostazioni | 9 / 10 / 12 | 12 | Título do Menu2 `!!` DE (abreviado) / IT |
| SetNotifications | Reminders | Erinnerungen | Rappels | Promemoria | 12 / 7 / 10 | 14 | Item de Ajustes |
| NotifStateOn | On | Aktiviert | Activés | Attivati | 9 / 7 / 8 | 18 | Sub-rótulo |
| NotifStateOff | Off | Deaktiviert | Désactivés | Disattivati | 11 / 10 / 11 | 18 | Sub-rótulo |
| SetBottle | My bottle | Meine Flasche | Ma gourde | Borraccia | 13 / 9 / 9 | 14 | Item de Ajustes `!` DE |
| BottleTitle | Bottle | Flasche | Gourde | Borraccia | 7 / 6 / 9 | 12 | Picker, topo |
| SetUnits | Units | Einheiten | Unités | Unità | 9 / 6 / 5 | 14 | Item |
| UnitsTitle | Units | Einheiten | Unités | Unità | 9 / 6 / 5 | 12 | Título do Menu2 |
| UnitsAuto | Automatic | Automatisch | Automatique | Automatico | 11 / 11 / 10 | 14 | Item |
| UnitsMetric | Metric | Metrisch | Métrique | Metrico | 8 / 8 / 7 | 14 | Item |
| UnitsMetricSub | ml, kg | ml, kg | ml, kg | ml, kg | 6 | 18 | Sub-rótulo |
| UnitsImperial | Imperial | Imperial | Impérial | Imperiale | 8 / 8 / 9 | 14 | Item |
| UnitsImperialSub | oz, lb | oz, lb | oz, lb | oz, lb | 6 | 18 | Sub-rótulo |
| SetSmartGoal | Smart goal | Auto-Ziel | Objectif auto | Obiettivo auto | 9 / 13 / 14 | 14 | Item (toggle) `!!` IT |
| SetSmartGoalSub | Adds after workout | Mehr bei Training | Selon vos séances | Più dopo lo sport | 17 / 17 / 17 | 18 | Sub-rótulo `!` |
| SetVibration | Vibration | Vibration | Vibration | Vibrazione | 9 / 9 / 10 | 14 | Item |
| SetVibrationSub | In the app | In der App | Dans l'app | Nell'app | 10 / 10 / 8 | 18 | Sub-rótulo |
| SetAppSounds | App sounds | App-Töne | Sons de l'app | Suoni | 8 / 13 / 5 | 14 | Item (só Forerunner) |
| SetResetToday | Reset today | Heute löschen | RAZ du jour | Azzera oggi | 13 / 11 / 11 | 14 | Item |
| ConfirmResetToday | Reset today's total? | Heutige Menge löschen? | Effacer le total du jour? | Azzerare il totale di oggi? | 22 / 25 / 27 | 32 | Confirmation |
| SetVersion | Version | Version | Version | Versione | 7 / 7 / 8 | 14 | Item |
| NotifTitle | Reminders | Erinnerungen | Rappels | Promemoria | 12 / 7 / 10 | 12 | Título do Menu2 `!!` DE |
| NotifEnabled | Enabled | Aktiviert | Activés | Attivati | 9 / 7 / 8 | 14 | Item (toggle) |
| NotifPace | Pace mode | Nach Plan | Rythme | Ritmo | 9 / 6 / 5 | 14 | Item (toggle) |
| NotifPaceSub | Only if behind | Nur bei Rückstand | Si en retard | Solo se indietro | 17 / 12 / 16 | 18 | Sub-rótulo `!` DE |
| NotifMode | Schedule | Zeitplan | Horaire | Orario | 8 / 7 / 6 | 14 | Item |
| NotifModeStd | Default | Standard | Par défaut | Predefinito | 8 / 10 / 11 | 14 | Item e sub-rótulo |
| NotifModeCustom | Custom | Benutzerdef. | Personnalisé | Personalizzato | 12 / 12 / 14 | 14 | Item e sub-rótulo `!!` IT |
| NotifStart | Start | Beginn | Début | Inizio | 6 / 5 / 6 | 12 | Item e título do picker |
| NotifEnd | End | Ende | Fin | Fine | 4 / 3 / 4 | 12 | Idem |
| NotifInterval | Interval | Intervall | Intervalle | Intervallo | 9 / 10 / 10 | 14 | Item |
| ReminderTitle | Time to drink water | Zeit zum Trinken | Pensez à boire | È ora di bere acqua | 16 / 14 / 19 | 20 | Notificação, título (`background`) |
| ReminderBody | $1$ / $2$ $3$ | igual | igual | igual | 15 | 20 | Notificação, corpo (`background`) |
| PostWorkoutTitle | Log workout water? | Wasser im Training? | Bu pendant l'effort? | Bevuto allenandoti? | 19 / 20 / 19 | 20 | Notificação pós-treino (`background`) `!!` FR |
| NightRecordTitle | Record in sight! | Rekord in Sicht! | Record en vue! | Record in vista! | 16 / 14 / 16 | 20 | Noturna de recorde (`background`) |
| NightRecordBody | $1$ left: $2$-day record | Noch $1$ für $2$ Tage | Reste $1$ pour $2$ jours | Ancora $1$ per $2$ giorni | 25 / 28 / 29 ("7500 ml", 365); real 21 / 24 / 25 | 28 | Noturna de recorde, corpo (`background`) `!!` FR/IT |
| NightTitle | Final stretch! | Endspurt! | Dernier effort! | Ultimo sforzo! | 9 / 15 / 14 | 20 | Noturna comum (`background`) |
| NightBody | $1$ to reach your goal | Noch $1$ bis zum Ziel | Objectif&#160;: encore $1$ | Obiettivo: ancora $1$ | 25 / 25 / 25 ("7500 ml") | 28 | Noturna comum, corpo (`background`) |
| GlanceNext | Next: $1$ | Nächste: $1$ | Rappel à $1$ | Prossimo: $1$ | 12 h: 17 / 17 / 18; 24 h: 14 / 14 / 15 | 17 | Glance, XTINY (`glance`) `!!` IT em 12 h |
| GlancePace | On pace | Im Plan | Dans les temps | In linea | 7 / 14 / 8 | 17 | Glance, linha de estado (`glance`) `!` FR |
| UnitMl / UnitOz / UnitL | ml / oz / L | igual | igual | igual | 2 / 2 / 1 | — | `background` / `background` / `glance` |
| DecimalSep | . | , | , | , | 1 | 1 | `glance` |
| UnitKg / UnitLb / UnitMin / UnitHour | kg / lb / min / h | igual | igual | igual | 2 / 2 / 3 / 1 | — | |
| TimeAm / TimePm | AM / PM | AM / PM | AM / PM | AM / PM | 2 | 2 | `glance` (só com o relógio em 12 h) |

### Casos críticos (DE/FR/IT)

1. **GoalReached (FR 17, IT 20; DE 14 no limite)**: "Objectif atteint" e "Obiettivo raggiunto" são as frases que a Garmin usa para meta atingida, e a regra é ter uma frase só por idioma. Não há abreviação natural. Na linha 1 da animação (78% da largura), o `drawFit` desce de SMALL para TINY/XTINY; 20 caracteres em XTINY cabem em ~170 px no fr255s. Se não couber no simulador: FR "Bravo!" (6) / IT "Fatto!" (6), mudando só a animação, porque a frase não aparece em outro lugar.
2. **SettingsTitle DE "Einstell." (9)**: "Einstellungen" tem 13 (> 12) e foi abreviado só no título. O item `OptSettings` continua com "Einstellungen" (13 ≤ 14). Em pixels, "Einstellungen" é mais estreito que "Configurações" (muitos i/l/t). Se o simulador fr255s mostrar que cabe, voltar para a forma completa, que é mais natural.
3. **NightRecordBody (FR 28, IT 29 no extremo)**: o extremo só acontece com 7500 ml faltando e uma sequência de 365 dias. O caso real fica em 24/25. A notificação é do sistema e quebra em linhas. Alternativa IT: "Ancora $1$ per $2$ gg" (26).
4. **HintHold FR "Maintenir +$1$" (18 com "1500 ml"; 17 com a garrafa padrão de 500 ml)**: "Maintenir : +$1$" teria 20. Se passar no XTINY: "Appui +$1$" (13), menos claro.
5. **WeightGoalResult IT "Obiett.: $1$" (16)**: "Obiettivo: 6000 ml" teria 18. "Obiett." é uma abreviação comum em italiano. Usa SMALL com `drawFit` a 66%, então em TINY cabe com folga. FR foi abreviado do mesmo jeito: "Obj. : $1$" (14).
6. **AchNoData (11–12, acima do limite nominal de 9)**: "Keine Daten" / "Sans données" / "Nessun dato" são os termos padrão e não há abreviação natural. A restrição real é a soma rótulo + valor na p.5 (≤ 74%, com os dois em XTINY no pior caso), e o pior par do PT era 21. Os rótulos de DE/FR/IT foram encurtados para ficar dentro disso: "Ø 7 Tage" + "Keine Daten" = 19; "Moy. 7 j" / "Objectif" + "Sans données" = 20; "Media 7 gg" + "Nessun dato" = 21. Na p.2 o valor usa `drawFit` a 66%.
7. **AchStatGoal sem "30"**: os rótulos "Zieltage" / "Objectif" / "Obiettivo" não dizem "30 dias", senão a linha passaria do limite com "Sem dados". O valor "23 von 30" / "23 sur 30" / "23 su 30" já mostra a janela.
8. **GlanceNext IT (18 em 12 h)**: na Itália o padrão é 24 h ("Prossimo: 14:00" = 15). Em 12 h vale o fallback da spec 10 (só a hora).
9. **MainOfGoal FR/IT ("140% de l'objectif" 18, "140% dell'obiettivo" 19)**: linha a 71%, TINY, 72% da largura (~157 px no fr255s). O `drawFit` desce para XTINY, onde cabe. Alternativa curta se não couber: FR "de l'obj." / IT "dell'obiett.".
10. **SetSmartGoal IT "Obiettivo auto" (14) e NotifModeCustom IT "Personalizzato" (14)**: no teto do item. São os termos Garmin ("Obiettivo automatico", "Personalizzato"). Fallback: "Obiett. auto" (12) / "Personalizz." (12). `AddCustom` IT já usa "Personalizza" (12, verbo de ação).
11. **AnimMedalTitle IT "Nuova medaglia!" (15)**: mesmo caso do ES "¡Nueva medalla!", já aceito (desce para TINY). DE "Neue Medaille!" fica em 14, no limite.
12. **UnitDayOne/Many IT "giorno"/"giorni" (6)**: 1 acima do limite nominal de 5. Na p.1 há folga (SMALL, 60%). No rótulo das medalhas (XTINY, 24% ≈ 52 px no fr255s), 6 letras em XTINY cabem justas. Conferir no simulador; fallback "gg".
13. **PostWorkoutTitle FR "Bu pendant l'effort?" (20)**: no limite do título da notificação. "Boire pendant l'effort" é a expressão usual em francês. Alternativa: "Bu en séance?" (13).

### Tipografia francesa
- **Antes de "!" e "?": sem espaço** em todas as strings FR. O U+202F (espaço fino não separável) não é Latin-1 e não há garantia de que as fontes `FONT_*` dos relógios tenham esse glifo. Se faltar, aparece um quadrado. Sem espaço é a convenção suíça e cabe melhor. Se o tester confirmar o glifo no fr255s e no fr265 em francês, dá para trocar (cada string ganha 1 caractere: GoalReached 18, AchNearOne 16, PostWorkoutTitle 21 > 20, que nesse caso precisaria do fallback).
- **Antes de ":"**: espaço normal nas strings de tela (`drawText` não quebra linha, então o espaço não separável não muda nada). Na notificação `NightBody`, o espaço é não separável (`&#160;`, Latin-1), porque o sistema quebra linhas ali.
- Separador decimal "," nos três idiomas ("1,2 L"). Sem separador de milhar ("2500 ml"), igual aos outros idiomas.

### Plural e outras notas para o programador
- **A regra atual funciona em DE/FR/IT**: `n == 1` → `...One`, qualquer outro valor → `...Many`. Única diferença: em francês, a norma tradicional usa singular para 0 ("0 jour"), e o app mostra "0 jours". Esse uso é comum e aceito no francês atual e na maioria dos apps, por isso **não peço mudança no código**. Para mostrar "0 jour", seria preciso que `StreakDaysOne` tivesse `$1$` em todos os idiomas e uma chave de regra por idioma (ex.: `PluralOneMax` = 1, ou 0/1 no FR), o que altera EN/PT/ES. Fica como decisão do comandante.
- `AchNearMany` só recebe 2 ou 3 (sempre plural). `NightRecordBody` só sai com recorde ≥ 2 (sempre plural). Nenhum dos dois depende da regra.
- **DateDM DE = "$1$.$2$"** ("12.12"): o alemão normalmente escreve "12.12." com ponto no fim, mas ele foi tirado para manter 5 caracteres (mesmo pior caso dos outros idiomas).
- **AnimGoalToday FR = "Bu : $1$"**: o número fica depois do texto. Funciona sem mudança, porque o código usa `Lang.format`.
- **Glifos fora do ASCII nas strings novas**: ä ö ü Ø (DE), é è à ç (FR), à è È ù (IT). Todos são Latin-1. O tester deve conferir "Ø" em XTINY (p.5) e "È" no título da notificação.
- **Percentual em FR**: o código monta "140% " + `MainOfGoal`. A tipografia francesa pede "140 %", mas a diferença é pequena e não vale uma chave nova.
- `TimeAm`/`TimePm` continuam "AM"/"PM": os três idiomas usam 24 h por padrão, e o texto só aparece se o usuário ativar 12 h.

---

## v1.1.0 — lista Hoje, quantidades rápidas, dias ativos, pausa e glance (2026-12-09)

Fontes: CLAUDE.md ("Versão 2", pacote v1.1.0) e specs 09, 10, 12 e 13. **Pior caso: Forerunner 255s (218×218)**; no glance, área de 140 px.
20 chaves novas, 1 com texto alterado (`UndoHintMenu`). Total: 116 chaves nos 6 arquivos, mesma ordem, 18 `scope`.
Contagem no pior caso, com placeholders substituídos (`ConfirmLogDelete`: `$1$` = "1500 ml", `$2$` = "10:30 PM"). `!!` = no limite; `!` = atenção.

### Onde ficam nos XML
- `AppNameShort` logo depois de `AppName` (`scope="glance"`).
- `UndoHintMenu` no lugar de sempre (texto novo).
- `LogBefore`, `LogEmpty`, `ConfirmLogDelete` num bloco "Lista Hoje" logo depois de `AddUndo`.
- `NotifStatePaused` logo depois de `NotifStateOff`; `SetQuick`…`QuickRemove` logo depois de `BottleTitle`.
- `NotifPause`…`NotifDaysMin` logo depois de `NotifInterval`.
- `GlancePaused` logo depois de `GlancePace` (`scope="glance"`).

### Tabela EN / PT / ES

| id | EN | PT | ES | nº car. EN/PT/ES | limite | onde aparece / escopo |
|---|---|---|---|---|---|---|
| AppNameShort | Water | Água | Agua | 5 / 4 / 4 | 8 | Título curto do glance — `glance` |
| UndoHintMenu | Edit in Today | Desfazer: Hoje | Deshacer: Hoy | 13 / 14 / 13 | 14 | Principal y=82%, XTINY, após ação de notificação (alterada) `!!` PT |
| LogBefore | Earlier | Antes | Antes | 7 / 5 / 5 | 15 | Sub-rótulo da linha "Antes" e do item Hoje |
| LogEmpty | No entries | Sem registros | Sin registros | 10 / 13 / 13 | 14 | Item único da lista vazia; sub-rótulo do item Hoje `!` |
| ConfirmLogDelete | Delete $1$ ($2$)? | Apagar $1$ ($2$)? | ¿Borrar $1$ ($2$)? | 26 / 26 / 27 | 32 | Confirmation |
| NotifStatePaused | Paused today | Pausados hoje | Pausadas hoy | 12 / 13 / 12 | 18 | Sub-rótulo de Lembretes em Ajustes |
| SetQuick | Amounts | Quantidades | Cantidades | 7 / 11 / 10 | 12 | Item de Ajustes e título do menu `!` PT |
| QuickAdd | Add | Adicionar | Añadir | 3 / 9 / 6 | 14 | Item do menu Quantidades |
| QuickReset | Use default | Usar padrão | Usar estándar | 11 / 11 / 13 | 14 | Item do menu Quantidades `!` ES |
| ConfirmQuickReset | Use default amounts? | Usar quantidades padrão? | ¿Usar cantidades estándar? | 20 / 24 / 26 | 32 | Confirmation |
| QuickEdit | Change | Alterar | Cambiar | 6 / 7 / 7 | 14 | Menu de ação do valor |
| QuickRemove | Remove | Remover | Quitar | 6 / 7 / 6 | 14 | Menu de ação do valor |
| NotifPause | Pause today | Pausar hoje | Pausar hoy | 11 / 11 / 10 | 14 | Toggle em Lembretes e em Opções |
| NotifPauseSub | Until tomorrow | Até amanhã | Hasta mañana | 14 / 10 / 12 | 18 | Sub-rótulo com a pausa ligada |
| NotifDays | Active days | Dias ativos | Días activos | 11 / 11 / 12 | 12 | Item 8 de Lembretes e título do submenu `!!` ES |
| DaysAll | Every day | Todos os dias | Todos los días | 9 / 13 / 14 | 18 | Sub-rótulo de Dias ativos |
| DaysWeekdays | Weekdays | Dias úteis | Lunes a viernes | 8 / 10 / 15 | 18 | Idem (seg–sex) |
| DaysWeekend | Weekends | Fim de semana | Fin de semana | 8 / 13 / 13 | 18 | Idem (sáb + dom) |
| NotifDaysMin | At least 1 day | Mínimo de 1 dia | Mínimo 1 día | 14 / 15 / 12 | 18 | Toast ao desmarcar o último dia |
| GlancePaused | Paused today | Pausados hoje | Pausadas hoy | 12 / 13 / 12 | 14 | Linha de estado do glance — `glance` |

### Tabela DE / FR / IT

| id | DE | FR | IT | nº car. DE/FR/IT | limite | onde aparece |
|---|---|---|---|---|---|---|
| AppNameShort | Wasser | Eau | Acqua | 6 / 3 / 5 | 8 | Glance — `glance` |
| UndoHintMenu | Löschen: Heute | Annuler : Auj. | Annulla: Oggi | 14 / 14 / 13 | 14 | Principal y=82% `!!` DE/FR |
| LogBefore | Zuvor | Plus tôt | Prima | 5 / 8 / 5 | 15 | Sub-rótulo |
| LogEmpty | Keine Einträge | Aucune entrée | Nessuna voce | 14 / 13 / 12 | 14 | Item / sub-rótulo `!!` DE |
| ConfirmLogDelete | $1$ ($2$) löschen? | Supprimer $1$ ($2$)? | Eliminare $1$ ($2$)? | 27 / 29 / 29 | 32 | Confirmation |
| NotifStatePaused | Heute pausiert | En pause auj. | In pausa oggi | 14 / 13 / 13 | 18 | Sub-rótulo |
| SetQuick | Mengen | Quantités | Quantità | 6 / 9 / 8 | 12 | Item e título |
| QuickAdd | Hinzufügen | Ajouter | Aggiungi | 10 / 7 / 8 | 14 | Item |
| QuickReset | Zurücksetzen | Réinitialiser | Ripristina | 12 / 13 / 10 | 14 | Item `!` FR |
| ConfirmQuickReset | Auf Standard zurücksetzen? | Réinitialiser les quantités? | Ripristinare le quantità? | 26 / 29 / 25 | 32 | Confirmation |
| QuickEdit | Ändern | Modifier | Modifica | 6 / 8 / 8 | 14 | Item |
| QuickRemove | Entfernen | Supprimer | Rimuovi | 9 / 9 / 7 | 14 | Item |
| NotifPause | Heute Pause | Pause du jour | Pausa oggi | 11 / 13 / 10 | 14 | Toggle `!` FR |
| NotifPauseSub | Bis morgen | Jusqu'à demain | Fino a domani | 10 / 14 / 13 | 18 | Sub-rótulo |
| NotifDays | Aktive Tage | Jours actifs | Giorni | 11 / 12 / 6 | 12 | Item e título `!!` FR; IT encurtado |
| DaysAll | Täglich | Tous les jours | Ogni giorno | 7 / 14 / 11 | 18 | Sub-rótulo |
| DaysWeekdays | Wochentags | En semaine | Lunedì-venerdì | 10 / 10 / 14 | 18 | Sub-rótulo |
| DaysWeekend | Am Wochenende | Le week-end | Fine settimana | 13 / 11 / 14 | 18 | Sub-rótulo |
| NotifDaysMin | Mindestens 1 Tag | Au moins 1 jour | Almeno 1 giorno | 16 / 15 / 15 | 18 | Toast |
| GlancePaused | Heute pausiert | En pause auj. | In pausa oggi | 14 / 13 / 13 | 14 | Glance — `glance` `!!` DE |

### Escolhas de texto

- **Concordância da pausa**: o que fica pausado são os lembretes. PT "Lembretes" (masc. pl.) → **"Pausados hoje"**; ES "Alertas" (fem. pl., nome usado no app inteiro) → **"Pausadas hoy"** (não "Pausados"). DE/IT não flexionam ("Heute pausiert", "In pausa oggi"); FR "En pause" é invariável. O glance usa o **mesmo texto** do sub-rótulo (a spec 10 sugeria o singular "Pausado hoje"; o plural concorda com o item que o usuário vê nos Ajustes e evita ler como "o app está pausado"). +1 caractere em PT, ainda dentro dos 14.
- **UndoHintMenu**: padrão "ação: lugar", o mesmo da versão anterior ("Desfazer no menu", DE "Rückgängig: Menü") e que nomeia o item exato do menu Adicionar (`AchToday`). PT "Desfazer: Hoje" no lugar de "Apague em Hoje" (spec): "Apague" no imperativo, logo depois de registrar, soa como uma ordem; "Desfazer" é a palavra que o usuário já conhece do aviso de 4 s. ES "Deshacer: Hoy" pelo mesmo motivo. EN mantém "Edit in Today", como pedido.
- **DaysWeekdays**: ES "Lunes a viernes" em vez de "Días laborables" (Espanha) / "Días hábiles" (América Latina): neutro e sem ambiguidade. DE "Wochentags" (não "Werktage", que no alemão pode incluir o sábado); IT "Lunedì-venerdì" (não "Feriali", que na Itália costuma incluir o sábado). Hífen ASCII, porque o travessão "–" não é Latin-1.
- **QuickReset / ConfirmQuickReset (DE/FR/IT)**: "Zurücksetzen" / "Réinitialiser" / "Ripristina" são os verbos que a Garmin usa para "restaurar o padrão". A confirmação repete o verbo do item ("Réinitialiser les quantités?"), o que deixa claro o que vai acontecer. A versão literal FR "Rétablir les quantités par défaut?" tinha 34 (> 32).
- **QuickRemove ES "Quitar"**: tira da lista, não apaga dado. "Eliminar"/"Borrar" ficam para o registro de água (`ConfirmLogDelete`).
- **ConfirmLogDelete**: verbo de exclusão de cada idioma (Apagar / Borrar / Löschen / Supprimer / Eliminare). Em DE o verbo vai no fim ("1500 ml (22:30) löschen?"), ordem natural; funciona porque o código usa `Lang.format`.
- **LogBefore**: FR "Plus tôt" (o "Avant" sozinho soa incompleto); DE "Zuvor"; IT "Prima".
- **LogEmpty IT "Nessuna voce"**: "Nessun registro" teria 15 (> 14).
- **NotifPause DE "Heute Pause"**: "Heute pausieren" tem 15 (> 14). FR "Pause du jour": "Pause aujourd'hui" tem 17.
- **AppNameShort**: palavra da categoria em cada idioma, como pedido pelo comandante.

### Casos críticos (v1.1.0)

1. **NotifDays IT** — "Giorni attivi" tem 13 (> 12 do título de Menu2). Ficou **"Giorni"** (6): dentro do menu Promemoria e com o sub-rótulo "Ogni giorno" / "Lunedì-venerdì" logo abaixo, o sentido fica claro. Se o título do Menu2 no fr255s couber 13 (letras estreitas: i, t, l), voltar para "Giorni attivi". ES "Días activos" e FR "Jours actifs" ficam em 12, no limite.
2. **UndoHintMenu (PT/DE/FR, 14)** — no limite, a 82% da altura (corda curta, XTINY, 58% da largura ≈ 126 px no fr255s). Fallbacks: PT "Veja em Hoje" (12), DE "Siehe Heute" (11), FR "Voir : Auj." (11).
3. **FR: o item Hoje é "Auj."** — `AchToday` (reutilizada como item do menu Adicionar e título da lista) é "Auj." em francês desde a v0.6.0, por causa do limite de 10 na p.2 das Conquistas. Num item de menu, uma abreviação isolada fica pobre, e a dica `UndoHintMenu` FR precisa repetir "Auj.". **Proposta ao comandante**: uma chave só para o item e o título da lista (ex.: `LogTitle`, "Aujourd'hui" = 11, cabe nos 12 do título; nos outros idiomas igual a `AchToday`). Com ela, a dica FR passaria a "Voir : Aujourd'hui" (18), longa demais; seria preciso "Annuler : liste" (15) ou manter "Auj." só na dica. Não criei a chave porque a spec 12 fixa `AchToday`.
4. **GlancePaused DE "Heute pausiert" (14)** — no limite. Com total 0 o texto tem 88% de 140 px ≈ 123 px: cabe. Com barra (55% ≈ 77 px ≈ 10 caracteres) **nenhum idioma cabe** (12 a 14 caracteres): vale o símbolo de pausa da spec 10, como previsto.
5. **LogEmpty DE "Keine Einträge" (14)** — no limite do item. Fallback: "Leer" (4).
6. **ConfirmLogDelete (FR/IT, 29)** — dentro dos 32 com o pior caso ("1500 ml", "10:30 PM"); em 24 h ("22:30") fica em 26. Sem risco.
7. **QuickReset FR "Réinitialiser" (13)** — dentro dos 14. Fallback: "Par défaut" (10).
8. **Toast `NotifDaysMin`** — o `showToast` do sistema pode mostrar em fonte grande; DE "Mindestens 1 Tag" (16) é o mais longo. Fallback: "Min. 1 Tag" (10).

### Para o programador
- `AddUndo` **removida** dos 6 XML pelo programador junto com a troca do item "Desfazer" pelo item "Hoje" (spec 12).
- `ConfirmLogDelete`: `$1$` = volume com unidade, `$2$` = hora pronta ("14:05", "2:05 PM" com `TimeAm`/`TimePm`, ou "--:--"). O código nunca troca a ordem (o DE põe o verbo no fim pelo próprio resource).
- `NotifStatePaused` e `GlancePaused` têm o mesmo texto em cada idioma, mas escopos diferentes; não unificar (o glance não enxerga chaves sem `scope`, e pôr `scope="glance"` na do app gastaria memória do glance só para o menu).
- Contagem de dias (`StreakDaysOne`/`StreakDaysMany`) no sub-rótulo de Dias ativos: em IT/DE/FR já funciona ("4 giorni", "4 Tage", "4 jours").
- Glifos novos fora do ASCII, todos Latin-1: ü ä (DE), é ô ç à (FR), ì à (IT), ñ á í (ES), ú á ê (PT).

---

## v1.2.0 — Sons (Ajustes → Sons, spec 14) — 2026-12-10

Fontes: CLAUDE.md ("Decisões 1.2.0") e `docs/screens/14-sounds.md`. Só Menu2 nativo (sem `drawFit`): o que vale é o limite de caracteres do Menu2 no pior caso 260×260, com conferência no fr255s (218 px). Nenhuma chave nova tem `scope` nem placeholder.
**17 chaves novas** (as 15 da spec + `SoundsOn`/`SoundsOff`), num bloco logo depois de `SetAppSounds`. `SetAppSounds` foi removida dos 6 XML pelo programador junto com o toggle. Total: 132 chaves.

### Mudança de chave: `SoundsOn` / `SoundsOff` (novas, fora da spec)
A spec reutilizava `NotifStateOn`/`NotifStateOff` no sub-rótulo de Sons em Ajustes. Conferência da concordância:

| Idioma | NotifStateOn/Off | Concorda com "Sons"? |
|---|---|---|
| EN | On / Off | sim (invariável) |
| PT | Ativados / Desativados | sim ("Sons", masc. pl.) |
| ES | **Activadas / Desactivadas** | **não**: concordam com "Alertas" (fem.); "Sonidos" é masculino → "Activados/Desactivados" |
| DE | Aktiviert / Deaktiviert | sim (invariável) |
| FR | Activés / Désactivés | sim ("Sons", masc. pl.) |
| IT | Attivati / Disattivati | sim ("Suoni", masc. pl.) |

Como o ES não serve, foram criadas `SoundsOn`/`SoundsOff` nos 6 idiomas (nos outros 5 com o mesmo texto de `NotifStateOn/Off`). **O programador usa `SoundsOn`/`SoundsOff`** nos casos 1 e 4 do resumo (spec 14, seção 1), não `NotifStateOn/Off`.

### Termo Garmin para "tons" (aviso `SoundsMuted`)
O aviso corresponde ao ajuste de sistema `tonesOn` ("Alert tones"). Nome nativo em cada idioma: EN "Alert Tones" (Sounds & Alerts), PT-BR "Tons de alerta", ES "Tonos de alerta", DE "Alarmtöne"/"Töne", FR "Tonalités des alertes", IT "Toni avvisi". O aviso usa a palavra-base de cada idioma (Tones / Tons / Tonos / Töne / Tonalités / Toni), para o usuário reconhecer o ajuste do relógio.

### Tabela EN / PT / ES

| id | EN | PT | ES | nº car. EN/PT/ES | limite | onde aparece |
|---|---|---|---|---|---|---|
| SetSounds | Sounds | Sons | Sonidos | 6 / 4 / 7 | 12 | Item de Ajustes e título do submenu Sons |
| SoundsOn | On | Ativados | Activados | 2 / 8 / 9 | 18 | Sub-rótulo de Sons em Ajustes (sons variados) |
| SoundsOff | Off | Desativados | Desactivados | 3 / 11 / 12 | 18 | Idem (os três em Sem som) |
| SoundsMuted | Tones off | Tons inativos | Tonos apagados | 9 / 13 / 14 | 14 | Item de aviso do submenu **e** sub-rótulo de Sons em Ajustes `!!` ES |
| SoundsMutedSub | Enable on watch | Ative no relógio | Activa en el reloj | 15 / 16 / 18 | 18 | Sub-rótulo do aviso `!!` ES |
| SoundGoal | Goal reached | Meta batida | Meta lograda | 12 / 11 / 12 | 12 | Item do submenu e título do menu de escolha `!!` EN/ES |
| SoundBest | New record | Novo recorde | Nuevo récord | 10 / 12 / 12 | 12 | Idem `!!` PT/ES |
| SoundMedal | Medal | Medalha | Medalla | 5 / 7 / 7 | 12 | Idem |
| SoundChosen | In use | Em uso | En uso | 6 / 6 / 6 | 18 | Sub-rótulo do som escolhido |
| ToneNone | No sound | Sem som | Sin sonido | 8 / 7 / 10 | 14 | Item / sub-rótulo |
| ToneClassic | Classic | Clássico | Clásico | 7 / 8 / 7 | 14 | Item / sub-rótulo |
| ToneAlert | Alert | Alerta | Alerta | 5 / 6 / 6 | 14 | Item / sub-rótulo |
| ToneBird | Bird | Pássaro | Pájaro | 4 / 7 / 6 | 14 | Item / sub-rótulo |
| ToneFanfare | Fanfare | Fanfarra | Fanfarria | 7 / 8 / 9 | 14 | Item / sub-rótulo (só `CUSTOM_TONES`) |
| ToneDrop | Drop | Gota | Gota | 4 / 4 / 4 | 14 | Idem |
| ToneVictory | Victory | Vitória | Victoria | 7 / 7 / 8 | 14 | Idem |
| ToneBell | Bell | Sino | Campana | 4 / 4 / 7 | 14 | Idem |

### Tabela DE / FR / IT

| id | DE | FR | IT | nº car. DE/FR/IT | limite | onde aparece |
|---|---|---|---|---|---|---|
| SetSounds | Töne | Sons | Suoni | 4 / 4 / 5 | 12 | Item e título |
| SoundsOn | Aktiviert | Activés | Attivati | 9 / 7 / 8 | 18 | Sub-rótulo |
| SoundsOff | Deaktiviert | Désactivés | Disattivati | 11 / 10 / 11 | 18 | Sub-rótulo |
| SoundsMuted | Uhrtöne aus | Sans tonalités | Toni spenti | 11 / 14 / 11 | 14 | Aviso / sub-rótulo `!!` FR |
| SoundsMutedSub | Uhr-Einstellungen | Paramètres montre | Impost. orologio | 17 / 17 / 16 | 18 | Sub-rótulo do aviso `!` DE/FR |
| SoundGoal | Ziel erfüllt | But atteint | Obiettivo OK | 12 / 11 / 12 | 12 | Item e título `!!` DE/IT |
| SoundBest | Neuer Rekord | Record battu | Nuovo record | 12 / 12 / 12 | 12 | Idem `!!` |
| SoundMedal | Medaille | Médaille | Medaglia | 8 / 8 / 8 | 12 | Idem |
| SoundChosen | Aktiv | Actuel | In uso | 5 / 6 / 6 | 18 | Sub-rótulo |
| ToneNone | Kein Ton | Aucun son | Nessun suono | 8 / 9 / 12 | 14 | Item / sub-rótulo |
| ToneClassic | Klassisch | Classique | Classico | 9 / 9 / 8 | 14 | Item / sub-rótulo |
| ToneAlert | Alarm | Alerte | Avviso | 5 / 6 / 6 | 14 | Item / sub-rótulo |
| ToneBird | Vogel | Oiseau | Uccello | 5 / 6 / 7 | 14 | Item / sub-rótulo |
| ToneFanfare | Fanfare | Fanfare | Fanfara | 7 / 7 / 7 | 14 | Idem |
| ToneDrop | Tropfen | Goutte | Goccia | 7 / 6 / 6 | 14 | Idem |
| ToneVictory | Sieg | Victoire | Vittoria | 4 / 8 / 8 | 14 | Idem |
| ToneBell | Glocke | Cloche | Campana | 6 / 6 / 7 | 14 | Idem |

### Escolhas de texto
- **SetSounds DE "Töne"**: termo da Garmin DE nos ajustes de som ("Töne"); "Sounds" seria anglicismo e "Klänge" soa a música. IT "Suoni", FR "Sons", ES "Sonidos".
- **SoundsMuted**: diz que os **tons do relógio** estão desligados (não que o app está mudo). PT "Tons desligados"/"Tons desativados" (15/16) passam de 14 → "Tons inativos" (13). ES "Tonos apagados" (14, no limite). FR "Tonalités désactivées" (21) não cabe → "Sans tonalités" (14). IT "Toni disattivati" (16) → "Toni spenti" (11). DE "Töne aus" (8), como os interruptores Garmin DE ("Aus").
- **SoundsMutedSub**: EN/PT/ES dizem a ação ("Enable on watch" / "Ative no relógio" / "Activa en el reloj"; tratamento por "tú", como o resto do ES do app). Em DE/FR/IT a forma com verbo passa de 18 ("In der Uhr aktivieren" 21, "Activer sur la montre" 21, "Attivali sull'orologio" 22), por isso apontam o lugar: "Uhr-Einstellungen" / "Paramètres montre" / "Impost. orologio" — com "relógio" explícito para não confundir com os Ajustes do app, onde o aviso aparece.
- **SoundChosen** no masculino em PT/ES/FR/IT: concorda com som/sonido/son/suono.
- **ToneNone**: "Sem som" / "Sin sonido" / "Kein Ton" / "Aucun son" / "Nessun suono"; evitei "Desligado"/"Off" porque o sub-rótulo do item de Ajustes já usa `SoundsOff` com outro sentido (os três em Sem som).
- **ToneAlert IT "Avviso"**: termo Garmin IT para alertas ("Toni avvisi"); "Allerta" soa a emergência. DE "Alarm" (Garmin DE "Alarmtöne").
- **ToneBird**: substantivo simples ("Pássaro", "Pájaro", "Vogel", "Oiseau", "Uccello"), como pede a spec para o `TONE_CANARY`.
- **SoundBest**: "Record" é a palavra corrente em FR e IT (igual ao `AchBestLine`/`AnimBestTitle` desses idiomas).

### Casos críticos (v1.2.0)
1. **SoundsMuted ES "Tonos apagados" e FR "Sans tonalités" (14)** — no teto do item; também aparece como sub-rótulo em Ajustes (limite 18, folga). Conferir no fr255s. Fallbacks: ES "Sin tonos" (9), FR "Bips coupés" (11).
2. **SoundsMutedSub ES "Activa en el reloj" (18)** — no teto do sub-rótulo. Fallback: "Actívalos: reloj" (16) ou "Ajustes del reloj" (17).
3. **SoundsMutedSub DE/FR (17)** — "Uhr-Einstellungen" e "Paramètres montre" têm letras largas (m, w). Fallbacks: DE "Uhr: Töne ein" (13), FR "Activer : montre" (16).
4. **ToneNone IT "Nessun suono" (12)** — dentro dos 14; como sub-rótulo do evento no submenu (18), folga boa.
5. **SoundsOn/Off** — ver "Mudança de chave" acima; sem eles, o ES mostraria "Sonidos / Desactivadas" (erro de gênero).

### Revisão após o beta (2026-12-10) — só valores, chaves iguais
Pedido do comandante (CLAUDE.md, "Depois da avaliação do beta"): rótulos dos eventos claros fora de contexto (também são título do menu de escolha, ≤ 12), marcação "Em uso" no lugar de "Selecionado", aviso de tons desligados claro quanto a serem os **tons do relógio**.
- **SoundGoal**: segue a frase de `GoalReached` de cada idioma quando cabe: EN "Goal reached" (12), ES "Meta lograda" (12). PT "Meta atingida" (13) não cabe → "Meta batida" (11, uso corrente no Brasil). DE "Ziel erreicht" (13) → "Ziel erfüllt" (12). FR "Objectif atteint" (16) → "But atteint" (11; "but" = objetivo, uso corrente). IT "Obiettivo raggiunto" (19) e "Meta raggiunta" (14) não cabem → "Obiettivo OK" (12; "OK" é comum nos menus Garmin IT).
- **SoundBest**: "New record" / "Novo recorde" / "Nuevo récord" / "Neuer Rekord" / "Nuovo record"; FR "Nouveau record" (14) → "Record battu" (12), expressão corrente.
- **SoundMedal**: mantido o substantivo simples. "Nova medalha" (12) caberia em PT, mas ES "Nueva medalla" (13), DE "Neue Medaille" (13), FR "Nouvelle médaille" (17) e IT "Nuova medaglia" (14) não; para os 6 idiomas ficarem paralelos, fica "Medalha"/"Medal"/… (decisão do comandante).
- **SoundChosen**: "In use" / "Em uso" / "En uso" / "In uso"; DE "Aktiv" ("In Verwendung" soa técnico e longo); FR "Actuel" ("Utilisé" soa a passado).
- **SoundsMuted**: "Tons desativados" (16) e "Tonos desactivados" (18) **não cabem** em 14 → mantidos "Tons inativos" (13) e "Tonos apagados" (14). DE passa a "Uhrtöne aus" (11), que diz explicitamente "tons do relógio". Nos demais o sub-rótulo (`SoundsMutedSub`) já aponta o relógio ("Ative no relógio", "Activa en el reloj", "Enable on watch", "Paramètres montre", "Impost. orologio", "Uhr-Einstellungen"); o par lido junto deixa claro que são os tons do relógio, não o app. Sem mudança nesses.
- **Críticos**: 9 dos 18 rótulos de evento ficam em 12, no teto do título de Menu2. Como item da lista (≤ 14) há folga; conferir o **título** no fr255s (218 px), em especial "Neuer Rekord", "Ziel erfüllt", "Obiettivo OK" e "Goal reached" (letras largas). Fallbacks se cortar: EN "Goal met" (8), PT/ES "Meta" (4), DE "Ziel" (4), IT "Obiettivo" (9), "Record battu"/"Neuer Rekord"/"Nuovo record"/"Nuevo récord"/"Novo recorde" → "Record"/"Rekord"/"Récord"/"Recorde" (6–7).

### Para o programador
- Sub-rótulo de Sons em Ajustes: caso 1 → `SoundsOff`; caso 2 → `SoundsMuted`; caso 3 → nome do som (`Tone*`); caso 4 → `SoundsOn`.
- `SetAppSounds`: remover dos 6 XML junto com o toggle antigo (já marcada `[REMOVE]`).
- Glifos fora do ASCII nas chaves novas, todos Latin-1: á í é (ES/PT), ö (DE), è é (FR).

## v1.3.0 — Só no pulso (Lembretes, spec 09) — 2026-12-13

Fonte: `docs/screens/09-notifications.md`, seção "v1.3.0 — No pulso". Menu2 nativo; **3 chaves novas**, escopo app (sem `scope`), sem placeholder, logo depois de `NotifPaceSub` nos 6 XML.

| id | EN | PT | ES | DE | FR | IT | nº car. EN/PT/ES/DE/FR/IT | limite | onde aparece |
|---|---|---|---|---|---|---|---|---|---|
| NotifWrist | On wrist only | Só no pulso | Solo en muñeca | Nur am Arm | Si portée | Solo al polso | 13 / 11 / 14 / 10 / 9 / 13 | 14 | Item 4 (toggle) de Lembretes `!!` ES |
| NotifWristSub | Removed: no alerts | Tirado: sem avisos | Quitado: sin aviso | Abgelegt: stumm | Retirée : silence | Tolto: silenzio | 18 / 18 / 18 / 15 / 17 / 15 | 18 | Sub-rótulo do item 4 `!!` EN/PT/ES |
| NotifNoHr | No HR: no alerts | Sem FC: sem avisos | Sin FC: sin avisos | Ohne HF: stumm | Sans FC : silence | Senza FC: silenzio | 16 / 18 / 18 / 14 / 17 / 18 | 18 | Sub-rótulo de aviso e toast ao ligar `!!` PT/ES/IT |

**Revisão pós-beta (2026-12-13, docs/reviews/beta-1.3.0.md, itens 3 e 4):** o sub-rótulo passa a dizer o **efeito** e o aviso a **consequência**, no padrão "causa: efeito". "Tirado/Removed/Quitado/Abgelegt/Retirée/Tolto" cobre também o relógio carregando (no cabo ele está fora do pulso); "carregando" explícito não cabe em 18 sem abreviar ("Cala fora/carreg." rejeitado). DE/FR/IT usam "stumm/silence/silenzio" (palavra dos ajustes de alerta do relógio) por falta de espaço para "keine Hinweise"/"aucun rappel"/"nessun avviso". DE "Nur getragen" → "Nur am Arm" (Garmin DE diz "am Handgelenk", que não cabe; "am Arm" é o uso coloquial); FR "Si au poignet" → "Si portée" (montre, feminino; paralelo a "Si en retard"). A explicação completa (FC no pulso desligada, carregando) fica na loja (FAQ) e no futuro "Por que não lembrou?".

### Escolhas de texto
- Sigla da FC como no relógio: HR (EN, "Wrist Heart Rate"), FC (PT/ES/FR/IT), HF (DE, "Herzfrequenz").
- **PT**: "FC no pulso" é o nome do sensor no relógio em PT-BR; por isso "Usa FC no pulso" / "Sem FC no pulso" em vez de "do pulso" (proposta do designer), mais curtos (15).
- **ES**: mantida a proposta; "Solo en la muñeca" (17) não cabe no item.
- **DE**: "Nur am Handgelenk" (17) não cabe → ~~"Nur getragen"~~ "Nur am Arm" (revisão pós-beta).
- **FR**: ~~"Si au poignet"~~ "Si portée" (revisão pós-beta; condição, como "Si en retard" do Ritmo); "Uniquement au poignet" (21) não cabe.
- **IT**: "Solo al polso", paralelo a "Solo se indietro".

### Casos críticos (v1.3.0)
1. **NotifWrist ES "Solo en muñeca" (14)** — no teto do item. Fallback: "Solo puesto" (11).
2. **NotifWristSub/NotifNoHr no teto (18)** em EN/PT/ES (e IT no aviso). `NotifNoHr` é também toast (`showToast`), que pode usar fonte maior: conferir no fr255s. Fallbacks: EN "Off: no alerts" (14) / "No HR: silent" (13); PT "Tirado: mudo" (12) / "Sem FC: mudo" (12); ES "Quitado: mudo" (13) / "Sin FC: mudo" (12); IT "Senza FC: muto" (14).
3. Glifos fora do ASCII: ó (PT "Só"), ñ (ES), é (FR "portée", "Retirée"), todos Latin-1.
