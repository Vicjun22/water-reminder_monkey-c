# Auditoria de segurança e privacidade — v1.2.0 (escolha das melodias)

Auditor: JARVIS (security-jarvis) · Data: 2026-12-10
Base: alterações sem commit comparadas com `HEAD` = `fa222a5` (1.1.0).
Escopo: `manifest.xml`, `monkey.jungle`, `source/Caps.mc`, `Feedback.mc`, `Store.mc` (esquema v7), `WaterLogic.mc`, `SettingsMenu.mc`, `OptionsMenu.mc`, `SoundsMenu.mc` (novo), testes `WaterLogicTest.mc`, strings dos 6 idiomas.
O código de produção não foi alterado.

## Veredito

**Aprovado para a loja quanto a segurança e privacidade.** Não há achado bloqueante nem importante. Encontrei 3 achados menores de robustez e 4 informativos. Nenhum deles expõe dados, abre conexão ou perde dados do usuário.

## Verificações sem achado

| Item | Resultado | Onde |
|---|---|---|
| Permissões | `manifest.xml` sem diff. Continuam só `Background`, `Notifications`, `UserProfile` e `ComplicationPublisher`. Tocar som (`Attention.playTone`) não exige permissão | `manifest.xml:71-76` |
| Comunicação externa | Nenhum uso de `Communications`, `makeWebRequest`, `openWebPage`, pedido de avaliação, BLE, `Sensor`, `Position` ou `Properties`/settings do celular. A versão 1.2.0 não traz settings pelo Garmin Connect, então não há nada vindo do celular para validar | busca em `source/` |
| Dados pessoais | Nada novo. `getProfile()` continua só em `ReminderService.quiet()` (`sleepTime`/`wakeTime`). Os novos `tonesOn`/`doNotDisturb` são configurações do aparelho, lidas na hora e nunca gravadas | `Feedback.mc:96-106` |
| Logs | Nenhum `System.println` em `source/` | busca |
| Background e glance | Não leem nem gravam as chaves 44–46. `Feedback` e `SoundsMenu` não têm anotação `(:background)`/`(:glance)`, então `ToneProfile` e as melodias ficam só no app | `Feedback.mc:6`, `SoundsMenu.mc` |
| Builds | Os 65 ids do manifest têm linha `excludeAnnotations` com as três escolhas, exceto `vivoactive5`/`vivoactive6`, que usam a base segura (`sounds;dots_left;custom_tones`, ou seja, sem sons e sem melodias). Não existe build com `CUSTOM_TONES` sem `SOUNDS`, e há teste para isso (`testCapsSounds`). Aparelho novo começa sem som | `monkey.jungle:38-120`, `WaterLogicTest.mc:637` |
| Migração v6→v7: idempotência | Só grava `TONE_NONE` nas chaves 44–46 que estão **ausentes**, então uma escolha feita depois nunca é sobrescrita. `K_SOUNDS` é apagada **depois** do laço. O esquema 7 é gravado por último. Esquema ≥ 7 (inclusive downgrade) retorna sem mexer em nada | `Store.mc:198-210`, `Store.mc:139-142` |
| Migração v6→v7: interrupção | Se falhar no meio do laço (por exemplo, Storage cheio), a exceção sobe antes do `deleteValue`, `load()` captura e a próxima abertura completa o que falta. Se falhar depois do `deleteValue` e antes do esquema, a nova execução encontra `K_SOUNDS` ausente e não faz nada nas chaves de som, porque elas já estão gravadas. Os passos v1–v6 seguem idempotentes. Testado (`testMigrationV7`, inclusive a retentativa) | `Store.mc:213-219`, `WaterLogicTest.mc:691-734` |
| Migração v6→v7: nenhum outro dado perdido | O bloco toca só nas chaves 20 e 44–46. O teste confere total, esquema e chaves. `fillBool(K_SOUNDS, true)` saiu do passo v1→v2, então uma instalação nova não cria a chave obsoleta. Nenhuma chave foi reutilizada (20 = antiga, 44–46 = novas, próxima livre 47) e há teste de chaves únicas | `Store.mc:21-23,37,447-449`, `WaterLogicTest.mc:1140-1150` |
| Validação das chaves 44–46 na leitura | `toneResolve` aceita só `Number` presente em `toneList(CUSTOM_TONES)`. Ausente, `String`, `Boolean`, `Float`, `Long`, negativo, id desconhecido (4–9, 99) ou melodia (10–13) num build sem `CUSTOM_TONES` viram o padrão do build. Testado com `null`, `-1`, `4`, `"1"`, `true` e `11` sem melodias | `WaterLogic.mc:592-597`, `Store.mc:240-243`, `WaterLogicTest.mc:654-667` |
| Validação na gravação | `setTone` confere o intervalo do evento **antes** de indexar `tones[event]`, recusa id fora da lista do build e só grava quando o som efetivo muda. A chave continua ausente enquanto o usuário não escolher, de modo que o padrão do build fica valendo | `Store.mc:629-638` |
| Índices | `soundEvent` sempre devolve 0–2. `MELODY_AT[k + 1]` com k em 0–3 cabe no array de 5 posições. `MELODY` tem 44 posições, com pares completos. `ToneMenu.open` só recebe evento validado (`SoundsDelegate.onSelect`). `MenuUtil.refresh` agora ignora índice −1 vindo de `findItemById` | `WaterLogic.mc:571-573`, `Feedback.mc:110-138`, `SoundsMenu.mc:67`, `OptionsMenu.mc:348` |
| `Feedback.play` | Retorna cedo sem `Caps.SOUNDS` ou sem `Attention has :playTone`. Para ids fora da lista ou melodia sem `CUSTOM_TONES`, não toca nada. A chamada fica em try/catch, e a vibração acontece antes, fora do bloco. Nunca roda no background | `Feedback.mc:118-143` |
| Gravação na escolha | `ToneDelegate` envolve `setTone` em try/catch, e a escolha vale em memória até o app fechar | `SoundsMenu.mc:117-121` |
| Discrição | Os sons dos eventos respeitam os tons do relógio desligados **e** o Não perturbe. Só a prévia, que é uma ação explícita do usuário, toca sempre | `Feedback.mc:60,102-106`, `SoundsMenu.mc:112` |

## Achados

### Bloqueantes
Nenhum.

### Importantes
Nenhum.

### Menores

**M1 — `tonesOff()`/`silenced()` não se protegem de `null` e agora rodam sempre.**
`Feedback.mc:98` (`!ds.tonesOn`) e `Feedback.mc:105` (`&& ds.doNotDisturb`).
Antes, o teste de `tonesOn` só rodava dentro de `tone()`, ou seja, com som ligado num Forerunner. Agora:
- `silenced()` roda em **toda** animação de conquista, em todos os aparelhos, inclusive vívoactive 5/6 e com "Sem som" (`Feedback.mc:60`);
- `tonesOff()` roda ao abrir Ajustes e Sons (`SoundsMenu.mc:31,40`).

Se algum firmware devolver `null` num desses campos, `!null` e `true && null` são erros de tipo **fatais**, que o try/catch não captura, e o app fecha ao abrir Ajustes ou ao bater a meta. A água já está gravada, mas a experiência quebra. A auditoria v1.1.0 (M4) já tinha tornado `doNotDisturb` null-safe no background (`ReminderService.mc:166`, `== true`), e aqui o mesmo padrão não foi seguido.
Correção sugerida:
```monkeyc
return (ds has :tonesOn) && ds.tonesOn == false;
...
return tonesOff() || ((ds has :doNotDisturb) && ds.doNotDisturb == true);
```
Em `animCue`, chamar `silenced()` só quando `Caps.SOUNDS && tone != TONE_NONE` (por exemplo, passar `false` e checar antes de `play`). Isso também poupa uma chamada a `getDeviceSettings()` por animação.

**M2 — O try/catch de `Feedback.play` não cobre erros fatais e falta um `has` para `ToneProfile`.**
`Feedback.mc:133-138`.
Em Monkey C, try/catch só captura `Lang.Exception` (por exemplo, `InvalidValueException`). Símbolo inexistente e tipo errado são erros fatais. Hoje a proteção contra eles é só a flag de build `Caps.CUSTOM_TONES`, que é correta e fica desligada por padrão. Mas um id de aparelho marcado por engano no `monkey.jungle` derrubaria o app na primeira melodia.
Correção sugerida (defesa extra, custo de poucos bytes): `Caps.CUSTOM_TONES && (Attention has :ToneProfile) && tone >= ...`. Se `ToneProfile` não existir, cair para `TONE_SUCCESS` em vez de ficar mudo.

**M3 — Janela curta em que a escolha "sons desligados" não vale, se a migração falhar no meio.**
`Store.mc:201-209` com `Store.mc:240-243`.
Se o Storage encher depois de gravar a chave 44 e antes da 45, o usuário que tinha "Sons do app" desligado ouve o padrão nas conquistas de recorde e medalha durante aquela sessão. A migração completa na próxima abertura, e nenhum dado se perde. É só um som indesejado, de baixa probabilidade.
Correção sugerida (opcional): em `load()`, se `K_SOUNDS` ainda for `false` (migração incompleta), tratar as chaves ausentes como `TONE_NONE` em memória. Outra opção é aceitar o risco e registrar a decisão no CLAUDE.md.

### Informativos

**I1 — Som novo por padrão para quem nunca teve som.**
`monkey.jungle` com `Store.mc:201-209`.
Usuários de fēnix, epix, MARQ, Descent, Enduro, Instinct, Venu e Approach tinham `K_SOUNDS = true`, gravado pelo `fillBool` antigo, mas sem item no menu. Depois da atualização, passam a ouvir som nas conquistas sem ter escolhido. Isso segue a decisão do usuário ("sons em todos os relógios, menos vívoactive 5/6"), respeita tons desligados e Não perturbe, e não envolve privacidade. Recomendo citar em "Novidades" na loja ("cada conquista agora tem som; escolha ou desligue em Ajustes → Sons").

**I2 — Downgrade seguido de nova atualização.**
Esse caso só acontece com sideload, porque a loja não faz downgrade. Um usuário vai da 1.2.0 para a 1.1.0, desliga "Sons do app" (o que grava `K_SOUNDS = false`) e volta para a 1.2.0. Com o esquema já em 7, a migração não roda: a escolha feita na 1.1.0 é ignorada e a chave 20 fica órfã, sem efeito. Não há perda nem erro, e a regra "esquema maior não é tocado" é intencional. Nenhuma ação necessária.

**I3 — `SoundsMenu.name` mapeia ids 4–9 para nomes de melodia.**
`SoundsMenu.mc:19-20`.
O código é inalcançável hoje, porque `Store.tones` sempre passa por `toneResolve` e o menu só usa `toneList`. O `clamp` impede um índice fora do array. Se um dia `name` receber um valor cru do Storage, ele mostraria um nome errado, sem crash. Nenhuma ação necessária.

**I4 — Prévia sem limite de repetição.**
`SoundsMenu.mc:112`.
Selecionar várias vezes seguidas enfileira ou corta tons. Isso não é risco de segurança: o programador já registrou que vai avaliar no relógio real. Fica anotado para o teste.

## Resumo

| Gravidade | Qtde | Itens |
|---|---|---|
| Bloqueante | 0 | — |
| Importante | 0 | — |
| Menor | 3 | M1 null-safe em `tonesOn`/`doNotDisturb` e `silenced()` só quando for tocar; M2 `has :ToneProfile`; M3 janela de migração parcial |
| Informativo | 4 | I1 som novo por padrão fora dos Forerunner; I2 downgrade; I3 `name` 4–9; I4 prévia sem debounce |

Recomendo aplicar M1 antes do envio à loja: são duas comparações e um `if`, e evitam um crash ao abrir Ajustes caso o firmware devolva `null`. M2 e M3 são opcionais.
