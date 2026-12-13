# Auditoria de segurança e privacidade — v1.3.0 (JARVIS)

Data: 2026-12-13. Escopo: `git diff master` na branch `versao-1.3.0`, ou seja, o ajuste "Só no pulso" (`source/Wrist.mc`, `Reminder.mc` K_WRIST=47, `ReminderService.mc`, `NotifMenu.mc`, `Store.mc`) e `Feedback.mc` (sons). Nenhum código de produção foi alterado.

## Resumo

**Veredito: pode ir para a loja quanto a segurança e privacidade.** Encontrei um achado médio (M1, risco de silêncio permanente, que é de comportamento e não de privacidade) e dois baixos/informativos.

| Verificação | Resultado |
|---|---|
| Permissões no `manifest.xml` | Sem mudança no diff. Continuam `Background`, `Notifications`, `UserProfile` e `ComplicationPublisher` (manifest.xml:72-75). |
| Comunicação | Nenhum uso de `Communications`, `makeWebRequest`, `Sensor` ou `SensorHistory` em `source/`. |
| `ActivityMonitor`/`Activity` no background | Não existe permissão com esses ids: conferi a lista de `<permission id>` em `bin/projectInfo.xml` do SDK 9.3.0. `Activity.getActivityInfo()` já roda no background desde a 0.2 (`inActivity`). Em runtime ainda falta testar no relógio real (ver M2). |
| Dado de FC | Só fica em variáveis locais (`Wrist.off`, `Wrist.current`, `NotifFmt.noHr`). Nada é gravado no Storage, e o único estado guardado é `NotifMenu._noHr` (Boolean). A FC não é exibida, só o texto "No wrist HR". Não há `System.println`. |
| K_WRIST inválido | `Reminder.readBool` (Reminder.mc:109-112) usa `instanceof Boolean`; qualquer outro valor vira `false` (desligado). Ausente = desligado, o padrão seguro. Não precisa subir o esquema, porque a chave é nova e o padrão é seguro (mesmo precedente de K_HIST_DAY). |
| Falha aberta | `Wrist.off` tem try/catch que retorna `false` (Wrist.mc:55-57). Sem API de Activity retorna `false` (:40-42). Sem API de histórico só conta o carregamento (:51-53). `when` nulo ou no futuro conta como recente (:74-76, :21-26). `NotifFmt.noHr` tem try/catch que retorna `false` (NotifMenu.mc:134-136). **Exceção: a ausência de amostra fecha em vez de abrir (M1).** |
| Ordem de decisão | ReminderService.mc:89-97: `shouldRemind` recebe `offWrist=false`. Só com resultado positivo se checa `quiet()`, depois `K_WRIST && Wrist.off()`, depois `inActivity()`, e retorna sem gravar nada (passo 3, como DND/sono). A noturna também é bloqueada, porque o passo 3 vem antes do 5, como na spec. Em `Reminder.shouldRemind` (Reminder.mc:427) a mesma regra é testada como função pura (WaterLogicTest.mc:394-415). |
| Pós-treino | `onActivityCompleted` (ReminderService.mc:51-69) não usa `Wrist` nem K_WRIST, então ignora o ajuste, como pedido. |
| Feedback.mc (sons) | O id do tom já chega validado (WaterLogic.mc:341-365, onde inválido = padrão). `melody()` devolve Bell para qualquer outro id e todas as notas ficam em 1568–4186 Hz. `ToneProfile` só é usado com `Caps.CUSTOM_TONES` e `has :ToneProfile`, com fallback para tons do sistema. Há try/catch. Não usa rede nem grava nada. Sem achados. |

## Achados

### M1 — Médio: "Só no pulso" silencia tudo quando não há nenhuma amostra de FC (falha fechada)
- **Arquivo:** source/Wrist.mc:45-54 (com :30-32)
- **Problema:** quando `currentHeartRate` é 0/nulo e `getHeartRateHistory(1, true).next()` retorna `null`, `sampleHr` fica `null` e `isOff` devolve `true`. Isso acontece com a FC no pulso desligada nos ajustes do relógio, com o histórico vazio após reset/atualização de firmware ou com o bug do iterador citado no fórum (Venu 2: amostras sempre inválidas). Com o ajuste ligado, lembretes e noturna somem sem prazo e sem aviso fora do app. O rótulo "No wrist HR" só aparece se o usuário abrir o menu Notificações. Não é vazamento de dado, mas contraria a regra "na dúvida, no pulso" que o próprio módulo declara (Wrist.mc:9).
- **Correção sugerida:** tratar "nenhuma amostra" como dúvida, com `if (s == null) { return charging; }` em vez de seguir para `isOff(null, null, …)`. O sinal de fora do pulso fica sendo só uma amostra presente e velha (> 10 min) ou igual a 255 (`INVALID_HR_SAMPLE`), que é o que o relógio grava quando é retirado (docs/offwrist-1.3.0.md, tabela). Ajustar o teste `Wrist.isOff(null, null, 0, false)` (WaterLogicTest.mc:408) para o novo contrato. Como opção, a glance com "Próximo: HH:MM" poderia mostrar "No wrist HR" quando o ajuste estiver ligado e a FC sumir. Isso é decisão de produto.
- **Validar no relógio real:** com o relógio fora do pulso, o histórico grava 255 ou para de gravar? Se parar de gravar, a correção acima precisa usar a idade da última amostra válida (`AGE_S`), sem tratar `null` como fora do pulso.

### M2 — Baixo: permissão de `ActivityMonitor` no background confirmada só pelo SDK
- **Arquivos:** source/Wrist.mc:45-46, source/ReminderService.mc:96
- **Problema:** `App_Types.html` marca `ActivityMonitor` com "*" (permissão), mas o SDK 9.3.0 não tem permissão com esse id. Um erro de permissão em runtime não é capturável pelo try/catch: derrubaria o processo de background e, com o ajuste ligado, nenhum lembrete apareceria (falha fechada). Com o ajuste desligado o código não roda, porque o `&&` faz curto-circuito.
- **Correção sugerida:** manter no roteiro do relógio real (já está em docs/offwrist-1.3.0.md:43) e no simulador usar "Trigger Background Event" com o ajuste ligado. Se aparecer erro, a saída é ficar só com `currentHeartRate` + carregamento, nunca acrescentar permissão nova.

### M3 — Informativo: constante `ActivityMonitor.INVALID_HR_SAMPLE` sem `has`
- **Arquivo:** source/Wrist.mc:25
- **Problema:** `hasHr` é chamada também em testes e no app sem a guarda `Toybox has :ActivityMonitor`. Constantes de enum do SDK são resolvidas na compilação, então o risco é mínimo. Se um "Symbol Not Found" aparecer no background de algum aparelho, este é um candidato.
- **Correção sugerida:** nenhuma agora. Se acontecer, trocar por uma constante local `INVALID_HR = 255`.

## Observações (sem gravidade)
- `NotifFmt.noHr` (NotifMenu.mc:113-137) percorre até 150 amostras a cada `onShow` do menu Notificações, só com o ajuste ligado. Não guarda nada. O custo fica para o performance-auditor.
- Com o carregador conectado, a decisão é "fora do pulso" mesmo com FC presente (Wrist.mc:31). É coerente com o parecer: não lembra enquanto carrega.
- Na loja/`PRIVACY.md`: citar que o ajuste opcional lê a FC do pulso só no momento do lembrete, sem gravar nem enviar. A promessa "nenhum dado sai do relógio" continua válida.
