# Como estender o WaterReminder

Nenhum código depende de ID de aparelho, resolução ou idioma. Layout em % de `dc.getWidth()/getHeight()`; capacidades com `has` (`Attention has :vibrate`, `Toybox has :Background`, `dc has :setAntiAlias`...).

## Novo aparelho

1. Conferir no SDK (`compiler.json`/`simulator.json` do aparelho): API ≥ 5.1.0 (`minApiLevel`), tela redonda, suporte a background e a `Notifications` (API 5.1.0).
2. Adicionar `<iq:product id="<id>"/>` em `manifest.xml`.
3. Ícone: se o tamanho do launcher icon for diferente de 40×40, apontar o aparelho para a pasta do tamanho em `monkey.jungle` (`<id>.resourcePath = $(<id>.resourcePath);resources-iconNN`; pastas existentes: 54, 56, 60, 65, 70). Tamanho novo: criar `resources-iconNN/drawables/` com `drawables.xml`, `launcher_icon.png` e `complication_icon.svg` (copiar de outra pasta).
4. **Sons do app** (Ajustes → Sons: som da meta, do recorde e da medalha, spec 14) e **melodias próprias**. Três capacidades de build em `monkey.jungle` (`source/Caps.mc`):
   - `Caps.SOUNDS`: por padrão o aparelho novo **não** tem sons. Habilitar só se o aparelho tiver `Attention.playTone` (símbolo `playTone` no `<id>.api.debug.xml` do SDK; os vívoactive 5/6 não têm): tirar `sounds` e pôr `no_sounds` no `excludeAnnotations`.
   - `Caps.CUSTOM_TONES` (Fanfarra, Gota, Vitória, Sino com `Attention.ToneProfile`): por padrão **desligado**. Ligar (`no_custom_tones` no lugar de `custom_tones`) só em relógio com **beeper** confirmado no aparelho real; relógios com alto-falante (fēnix 8, FR570/970, Venu 3/4…) não tocam `ToneProfile` (`docs/sounds-1.2.0.md`). Sem ele, a lista mostra só Sem som, Clássico, Alerta e Pássaro.
   - `Caps.SOUND_DEFAULT_ON` (padrão dos três sons quando a chave está ausente ou inválida): por padrão **desligado**, ou seja, o aparelho novo começa em **Sem som** e o usuário liga em Ajustes → Sons. Ligado (`sound_default_off` no lugar de `sound_default_on`) só nos Forerunner, que já tinham som na 1.1.0 (decisão do usuário, 1.2.0). Com ele: Fanfarra/Vitória/Sino com `CUSTOM_TONES`, senão Clássico.
   - A linha do aparelho **substitui** a do `base`, por isso lista sempre as quatro capacidades. Exemplo com sons, sem melodias, pontos à direita, começando em Sem som:
   ```
   <id>.excludeAnnotations = no_sounds;dots_left;custom_tones;sound_default_on
   ```
4b. **Lado do indicador de página** (Conquistas, 2 páginas; `Caps.DOTS_LEFT`): por padrão o aparelho novo tem os pontos à **direita** (seguro para relógios com botões à direita, como os vívoactive). Se as teclas que trocam de página (UP/DOWN) ficam à esquerda, como nos Forerunner, acrescentar `dots_right` no `excludeAnnotations` do aparelho em `monkey.jungle`, junto com o que já houver:
   ```
   <id>.excludeAnnotations = no_sounds;dots_right;custom_tones;sound_default_on
   ```
   (sem sons: `<id>.excludeAnnotations = sounds;dots_right;custom_tones;sound_default_on`). Hoje à esquerda: todos com UP/DOWN (Forerunner, fēnix, epix, MARQ, D2, Descent, Enduro, Instinct).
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
- Dados: `Store.SCHEMA_VERSION` (hoje 7). Toda mudança de formato ganha um passo em `Store.migrate()` idempotente e um teste de migração (ver `testMigrationV1`…`V3` e `testMigrationV7`). Água sempre em ml; peso em décimos de kg.
- Permissões: `Background`, `Notifications`, `UserProfile` (histórico de atividades: início e duração, para a meta inteligente e a pergunta pós-treino; e `getProfile()` só para `sleepTime`/`wakeTime`, no background, para não lembrar no horário de sono) e `ComplicationPublisher` (0.6.0: publica o % do dia; `Toybox.Complications`, API 4.2.0; sem a API o app só deixa de publicar). "Não perturbe" vem de `DeviceSettings.doNotDisturb` (checado com `has`). Aparelho novo precisa de `UserProfile.getUserActivityHistory` (API 3.3.0) e `Background.registerForActivityCompletedEvent` (3.0.10); sem eles a meta inteligente simplesmente não soma e a pergunta pós-treino não aparece.
