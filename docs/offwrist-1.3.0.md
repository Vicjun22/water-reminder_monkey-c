# Parecer técnico 1.3.0 — "Só lembrar com o relógio no pulso"

Especialista Connect IQ, 2026-12-13, SDK 9.3.0, 65 ids, `minApiLevel` 5.1.0.

## Veredito
Viável **sem permissão nova**. Não usar `SensorHistory`.

## 1. API
| Opção | Permissão | Background | Sinal de "fora do pulso" | Uso |
|---|---|---|---|---|
| `Activity.getActivityInfo().currentHeartRate` (API 1.0.0) | nenhuma (já usada em `inActivity()`) | sim | `null` | **sinal principal**, mais rápido (segundos a minutos) |
| `ActivityMonitor.getHeartRateHistory(1, true)` (API 1.2.1) | nenhuma (não existe permissão `ActivityMonitor` em `bin/projectInfo.xml`) | sim (a testar) | `heartRate == 255` (`INVALID_HR_SAMPLE`) ou amostra velha | **confirmação** |
| `SensorHistory.getHeartRateHistory` (API 2.1.0) | `SensorHistory` | sim | `data == null` | não usar: mesmo dado, permissão a mais |
| `Toybox.Sensor` | `Sensor` | não para watch app | — | não serve |

Certo (SDK): os 65 ids têm FC no pulso (`simulator.json` de todos traz `sensorHistory` tipo `heartrate`, intervalo 60 s); os 65 estão na lista de aparelhos de `HeartRateIterator`. Nenhum id precisa de `Caps` para esconder o ajuste.
Obs.: a tabela de `App_Types.html` marca `ActivityMonitor` com "*" (permissão), mas não existe permissão com esse id; confirmar com o build (o compilador acusa se faltar).
Glance: não precisa (o glance não decide lembrete).

## 2. Critério (no background, só se o ajuste estiver ligado)
- No pulso = `currentHeartRate != null && > 0` **ou** amostra mais nova de `ActivityMonitor.getHeartRateHistory(1, true)` com `heartRate != 255`, `!= null` e `when` há ≤ 10 min.
- Fora do pulso = as duas falham, **ou** `System.getSystemStats().charging == true` (API 3.0.0, `has :charging`).
- **Correção pós-auditoria (M1):** histórico sem nenhuma amostra conta como "no pulso" (só o carregamento decide). Fora do pulso só com a amostra mais nova = 255 ou com mais de 10 min, ou carregando. O aviso "Sem FC do pulso" do app usa a mesma função (`Wrist.seen`, janela de 2 h, até 150 amostras): sem nenhuma amostra também não avisa, porque nesse caso os lembretes não são calados.
- Falha aberta: API ausente (`has`) ou exceção → considerar "no pulso" (lembra).
- Iterar 1 item; não guardar nada. Custo estimado < 1 KB de código; background hoje ~7,7 KB de 64 KB.

## 3. Riscos
- **"FC no pulso" desligada no relógio** (ou só cinta peitoral): não há API para ler esse ajuste (`DeviceSettings` não tem campo). Os dois sinais ficam vazios e o filtro calaria todos os lembretes. Mitigação no app: ao ligar o ajuste e ao abrir Notificações, se `currentHeartRate == null` e nenhuma amostra válida no histórico das últimas 2 h, mostrar sublabel/aviso "Sem FC do pulso". Texto do ajuste deve dizer que depende da FC no pulso.
- **Latência**: histórico grava a cada 1–2 min; `currentHeartRate` vira `null` em segundos a minutos (fórum relata ambos). Logo após tirar, pode ainda lembrar uma vez: aceitável.
- **Falso "no pulso"**: relógio sobre superfície branca/brilhante engana o sensor óptico (fórum). Sem mitigação.
- **Carregando**: normalmente sem FC; `charging` cobre os casos em que o sensor ainda lê algo.
- Bug histórico do Venu 2 (iterador sempre inválido) não afeta os 65 ids, mas por isso o `currentHeartRate` é o sinal principal.

## 4. Permissão e loja
Sem permissão nova a lista de permissões da loja não muda e o usuário não precisa reaceitar na atualização. Preferível a `SensorHistory`. Na loja: citar "não lembra com o relógio fora do pulso (opcional)" e nada sobre coleta (nada é gravado).

## 5. Ordem de decisão
Passo 3, junto com DND/sono: parâmetro novo (ou somado a `quiet`) em `Reminder.shouldRemind`; nada e sem gravar (o próximo disparo tenta de novo). Calcular **só se** os passos 1–2 passaram (como `quiet()`).
- **Noturna**: respeita (já está depois do passo 3; tenta no próximo disparo dentro da janela).
- **Pós-treino**: **não** aplicar. Acabou de treinar = está com o relógio; e quem treina com cinta peitoral e FC do pulso desligada perderia a pergunta.

## Testar
- Simulador: `currentHeartRate` nulo/valor (Simulation > Activity Data / sensores) e histórico com 255; background via "Trigger Background Event".
- Relógio real (FR255 MIP e um AMOLED): tirar o relógio e esperar 2 disparos; carregando; FC no pulso desligada (aviso aparece?); `currentHeartRate` no background sem atividade; `ActivityMonitor` no background sem erro de permissão.

Fontes: `doc/Toybox/ActivityMonitor*.html`, `SensorHistory.html`, `Activity/Info.html`, `System/Stats.html`, `bin/projectInfo.xml`, `Devices/*/simulator.json`; fórum: https://forums.garmin.com/developer/connect-iq/f/discussion/400174/wrist-removal-detection , https://forums.garmin.com/developer/connect-iq/f/discussion/318146/watch-face-heart-rate-null-to-trigger-blank-screen , https://forums.garmin.com/developer/connect-iq/i/bug-reports/the-heart-rate-history-iterator-never-returns-valid-data-on-the-venu2
