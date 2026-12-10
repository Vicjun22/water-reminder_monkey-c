# Como estender o WaterReminder

Nenhum código depende de ID de aparelho, resolução ou idioma. Layout em % de `dc.getWidth()/getHeight()`; capacidades com `has` (`Attention has :vibrate`, `Toybox has :Background`, `dc has :setAntiAlias`...).

## Novo aparelho

1. Conferir no SDK (`compiler.json`/`simulator.json` do aparelho): API ≥ 5.1.0 (`minApiLevel`), tela redonda, suporte a background e a `Notifications` (API 5.1.0).
2. Adicionar `<iq:product id="<id>"/>` em `manifest.xml`.
3. Ícone: se o tamanho do launcher icon for diferente de 40×40, apontar o aparelho para a pasta do tamanho em `monkey.jungle` (`<id>.resourcePath = $(<id>.resourcePath);resources-iconNN`; pastas existentes: 54, 56, 60, 65, 70). Tamanho novo: criar `resources-iconNN/drawables/` com `drawables.xml`, `launcher_icon.png` e `complication_icon.svg` (copiar de outra pasta).
4. **Sons do app** (toggle "Sons do app" em Ajustes, tom ao bater a meta e no novo recorde): por padrão o aparelho novo **não** tem sons. Para habilitar, adicionar em `monkey.jungle`:
   ```
   <id>.excludeAnnotations = no_sounds
   ```
   Isso troca `Caps.SOUNDS` para `true` naquele build (`source/Caps.mc`). Habilitar só em aparelhos com alto-falante/buzzer que toque `Attention.playTone` de verdade (hoje: só os Forerunner, decisão do usuário; nunca os vívoactive).
4b. **Lado do indicador de página** (Conquistas, 2 páginas; `Caps.DOTS_LEFT`): por padrão o aparelho novo tem os pontos à **direita** (seguro para relógios com botões à direita, como os vívoactive). Se as teclas que trocam de página (UP/DOWN) ficam à esquerda, como nos Forerunner, acrescentar `dots_right` no `excludeAnnotations` do aparelho em `monkey.jungle`, junto com o que já houver:
   ```
   <id>.excludeAnnotations = no_sounds;dots_right
   ```
   (sem sons: `<id>.excludeAnnotations = sounds;dots_right`). Hoje à esquerda: fr255, fr255m, fr265.
5. Compilar com `-l 3 -w` (zero avisos) e testar no simulador: tela principal, menus, pickers, animações, toque (se houver), todos os caminhos por botão, o **glance** (área do glance vem de `dc.getWidth()/getHeight()`, nada a configurar) e a notificação do lembrete com o botão "+garrafa".
   - Unidades: nada a fazer. Ajustes → Unidades (Automático / Métrico / Imperial, chave `K_UNITS` = 30); Automático segue `DeviceSettings.weightUnits`. Uma função decide para app, glance e background: `Reminder.imperial()`. Testar as 3 opções e a unidade do relógio no simulador.
6. Se o aparelho não tiver UP/DOWN ou MENU, nada muda no código: toda ação já tem caminho por toque/swipe e pelos botões disponíveis (ver specs em `docs/screens/`).

## Novo idioma

1. Adicionar `<iq:language><código></iq:language>` em `manifest.xml` (códigos ISO 639-2 do SDK, ex.: `deu`, `fre`, `ita`).
2. Copiar `resources/strings/strings.xml` para `resources-<código>/strings/strings.xml` e traduzir **todas** as chaves (mesmos IDs). Manter os atributos `scope` exatamente como no inglês: `scope="background"` em `ReminderTitle`, `ReminderBody`, `PostWorkoutTitle`, `UnitMl`, `UnitOz` (usadas pelo background e pelo glance) e `scope="glance"` em `AppName`, `UnitL`, `DecimalSep` (glance). `DecimalSep` é o separador decimal do idioma (1 caractere: "." ou ",").
3. Respeitar os limites de caracteres de `docs/strings.md` (pior caso 260×260) e validar no simulador fr255.
4. Nenhuma lógica depende do idioma: números decimais (só litros no glance) usam `DecimalSep`; plurais usam `StreakDaysOne`/`StreakDaysMany` e `UnitDayOne`/`UnitDayMany` (regra n == 1); números sem separador de milhar.

## Onde fica cada parte do código (contextos de memória)

| Contexto | Limite | Código incluído |
|---|---|---|
| Background (lembrete e pós-treino) | 64 KB | `WaterReminderApp`, `ReminderService`, `Reminder`, `Workouts` (`(:background)`) |
| Glance | 64 KB | `WaterReminderApp`, `WaterGlanceView`, `GlanceFmt`, `Reminder` (`(:glance)`) |
| App | 512–768 KB | todo o resto |

- O background e o glance leem o Storage só pelas funções de `Reminder` (nunca `Store`). Chave nova que eles precisem ler vai em `Reminder` com o mesmo número em `Store` (teste `testSharedKeys`).
- Dados: `Store.SCHEMA_VERSION` (hoje 4). Toda mudança de formato ganha um passo em `Store.migrate()` idempotente e um teste de migração (ver `testMigrationV1`/`V2`/`V3`). Água sempre em ml; peso em décimos de kg.
- Permissões: `Background`, `Notifications`, `UserProfile` (histórico de atividades: início e duração, para a meta inteligente e a pergunta pós-treino; e `getProfile()` só para `sleepTime`/`wakeTime`, no background, para não lembrar no horário de sono) e `ComplicationPublisher` (0.6.0: publica o % do dia; `Toybox.Complications`, API 4.2.0; sem a API o app só deixa de publicar). "Não perturbe" vem de `DeviceSettings.doNotDisturb` (checado com `has`). Aparelho novo precisa de `UserProfile.getUserActivityHistory` (API 3.3.0) e `Background.registerForActivityCompletedEvent` (3.0.10); sem eles a meta inteligente simplesmente não soma e a pergunta pós-treino não aparece.
