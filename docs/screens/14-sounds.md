# 14 — Sons (Ajustes → Sons) — v1.2.0

## Objetivo
O usuário escolhe, no relógio, o som de cada comemoração do app (meta atingida, novo recorde, nova medalha), ouve uma prévia antes de decidir e pode deixar qualquer um em "Sem som". O som do **lembrete** (notificação) não entra aqui: ele segue os alertas do relógio e o app não consegue mudá-lo (parecer `docs/sounds-1.2.0.md`).

Fontes: CLAUDE.md ("Parecer técnico 1.2.0", "Decisões 1.2.0"), `docs/sounds-1.2.0.md`, 06-settings, 13-quick-amounts.

## Onde existe
- Só em builds com `Caps.SOUNDS`: todos os aparelhos **menos vívoactive 5 e 6** (decisão do usuário 1.2.0). Nos vívoactive o item não aparece e nada desta spec se aplica.
- As 4 melodias próprias (Fanfarra, Gota, Vitória, Sino) só aparecem em builds com `Caps.CUSTOM_TONES` (relógios com beeper confirmados). Nos demais (Venu 3/4, fēnix 8, FR570/970, D2 Mach 2, Approach S72…) a lista tem só os 4 itens de sistema.
- Tudo é Menu2 nativo: nenhuma tela desenhada pelo app, nenhuma fonte ou cor própria, nenhum bitmap.

## Dados (decisões 1.2.0)
- `K_TONE_GOAL` = 44, `K_TONE_BEST` = 45, `K_TONE_MEDAL` = 46. Cada uma guarda o **id estável** do som:

| id | Som | Tocado com | Build |
|---|---|---|---|
| 0 | Sem som | — | todos |
| 1 | Clássico | `TONE_SUCCESS` (o som atual) | todos |
| 2 | Alerta | `TONE_ALERT_HI` | todos |
| 3 | Pássaro | `TONE_CANARY` | todos |
| 10 | Fanfarra | `ToneProfile` | `CUSTOM_TONES` |
| 11 | Gota | `ToneProfile` | `CUSTOM_TONES` |
| 12 | Vitória | `ToneProfile` | `CUSTOM_TONES` |
| 13 | Sino | `ToneProfile` | `CUSTOM_TONES` |

- Padrão (chave ausente, valor inválido ou melodia própria num build sem `CUSTOM_TONES`), por build:
  - **Sem `Caps.SOUND_DEFAULT_ON`** (relógios que não tinham som na 1.1.0: todos os não Forerunner — fēnix, epix, MARQ, D2, Descent, Enduro, Instinct, Venu, Approach; decisão do usuário após a avaliação do beta): **Sem som (0)** nos três. Vale para instalação nova, migração e valor inválido. O usuário liga em Ajustes → Sons.
  - **Com `Caps.SOUND_DEFAULT_ON`** (só Forerunner): com `CUSTOM_TONES` meta = Fanfarra (10), recorde = Vitória (12), medalha = Sino (13); sem `CUSTOM_TONES`, Clássico (1) nos três.
- Migração v6→v7 (programador): `K_SOUNDS == false` → grava 0 nas três; senão deixa as três ausentes. `K_SOUNDS` só sai depois de migrada.
- A tela sempre mostra o valor **efetivo** (já resolvido para o padrão do build), nunca o bruto.
- Correções pós-verificação 1.2.0: chave **presente e inválida** (tipo errado, id fora da lista, melodia num build sem melodias) é regravada com o padrão do build ao abrir o app; chave **ausente** continua ausente (o padrão nunca fica congelado). Se a migração for interrompida com `K_SOUNDS == false` ainda gravado, as chaves ausentes valem Sem som em memória. Firmware sem `Attention.ToneProfile` toca Clássico no lugar da melodia.

## 1. Item em Ajustes (substitui o toggle "Sons do app")

Mesma posição do antigo toggle: logo abaixo de Vibração (preferências de feedback juntas).

| # | Tipo | id | Rótulo | Sub-rótulo | Ao escolher |
|---|---|---|---|---|---|
| 6 | **`MenuItem`** (era `ToggleMenuItem`) | `SET_SOUNDS` | `SetSounds` | resumo (abaixo) | abre o submenu Sons |

**Sub-rótulo (resumo), na ordem de prioridade:**
1. Os três em Sem som → `NotifStateOff` ("Desativados").
2. `tonesOn` falso (checado com `has`) → `SoundsMuted` ("Tons inativos"): o usuário vê em Ajustes que nada vai tocar, mesmo com sons escolhidos.
3. Os três com o mesmo som → o nome do som (ex.: "Clássico", padrão de quem está sem `CUSTOM_TONES`).
4. Caso contrário → `NotifStateOn` ("Ativados").

- `onShow` de Ajustes atualiza também este sub-rótulo (índice 5 quando o item existe: Lembretes 0, Garrafa 1, Quantidades 2, Unidades 3, Vibração 4, Sons 5). Sem `Caps.SOUNDS` o item não existe e os índices de Zerar hoje/Versão não são atualizados (não precisam).
- `NotifStateOn`/`NotifStateOff` são plurais masculinos em PT/ES/FR/IT ("Lembretes", "Sons"), por isso servem aqui. Localização confere os 6 idiomas; se algum não concordar, cria `SoundsOn`/`SoundsOff`.

## 2. Submenu Sons (Menu2)

```
      .-~~  Sons  ~~-.           título: SetSounds
    /> Meta            \         SoundGoal (foco inicial)
   |   Fanfarra         |        sub-rótulo = som escolhido
   |   Recorde          |        SoundBest
   |   Vitória          |
   |   Medalha          |        SoundMedal
   |   Sino             |
    \  Tons inativos   /         só se tonesOn == false (item de aviso, último)
      '-. Ative no relógio'      sub-rótulo: SoundsMutedSub
```

| # | id | Rótulo | Sub-rótulo | Visível | Ao escolher |
|---|---|---|---|---|---|
| 0 | `SND_GOAL` (44) | `SoundGoal` | nome do som de `K_TONE_GOAL` | sempre | abre o menu de escolha da meta |
| 1 | `SND_BEST` (45) | `SoundBest` | nome do som de `K_TONE_BEST` | sempre | idem, recorde |
| 2 | `SND_MEDAL` (46) | `SoundMedal` | nome do som de `K_TONE_MEDAL` | sempre | idem, medalha |
| 3 | `SND_MUTED` | `SoundsMuted` | `SoundsMutedSub` | só com `tonesOn` falso | **nada** (item informativo, como Versão) |

- **Foco inicial: o primeiro item (Meta)**, sem chamar `setFocus` (regra: nunca `Menu2.setFocus(0)`; usar `MenuUtil.focus`, que já ignora o índice 0). Com os tons desligados o aviso é o **último** item (decisão do comandante após a avaliação do beta): o foco começa em Meta e o aviso aparece ao rolar até o fim; o sub-rótulo de Sons em Ajustes ("Tons inativos") já avisa antes de entrar.
- **Aviso como item, não no título**: o título nativo tem ≤ 12 caracteres e "Tons desligados" não cabe nos 6 idiomas; trocar o título também apagaria o nome da tela. Um item sem ação não quebra a navegação (mesmo padrão de Versão em Ajustes). O aviso não abre os ajustes do relógio (não há API).
- `tonesOn` é lido ao abrir o submenu; não há atualização ao vivo (mudar os tons exige sair do app).
- `onShow` atualiza os sub-rótulos dos 3 eventos (ao voltar do menu de escolha), localizando os itens pelo id (`findItemById`).
- **Por que rótulos curtos ("Meta", "Recorde", "Medalha")**: a mesma string serve de título do menu de escolha (≤ 12) e o contexto "Sons" já diz que é o som do evento. "Meta atingida"/"Nueva medalla" passariam de 12 em PT/ES e "Objectif atteint" passaria de 14 em FR.
- BACK volta a Ajustes.

## 3. Menu de escolha de um evento (Menu2, um por evento)

```
      .-~~  Meta  ~~-.           título: SoundGoal / SoundBest / SoundMedal
    /  Sem som         \
   |   Clássico         |
   |   Alerta           |
   |   Pássaro          |
   |>  Fanfarra         |        foco inicial no escolhido
   |   Selecionado      |        sub-rótulo SoundChosen só no escolhido
   |   Gota             |        (Fanfarra…Sino só com CUSTOM_TONES)
    \  Vitória         /
      '-.  Sino    .-'
```

| # | id (= id estável) | Rótulo | Sub-rótulo | Visível |
|---|---|---|---|---|
| 1 | 0 | `ToneNone` | `SoundChosen` se for o escolhido | sempre |
| 2 | 1 | `ToneClassic` | idem | sempre |
| 3 | 2 | `ToneAlert` | idem | sempre |
| 4 | 3 | `ToneBird` | idem | sempre |
| 5 | 10 | `ToneFanfare` | idem | `CUSTOM_TONES` |
| 6 | 11 | `ToneDrop` | idem | `CUSTOM_TONES` |
| 7 | 12 | `ToneVictory` | idem | `CUSTOM_TONES` |
| 8 | 13 | `ToneBell` | idem | `CUSTOM_TONES` |

Ordem fixa: "Sem som" primeiro (como "Desligado" nas listas nativas de tons/alertas), depois os tons do sistema, depois as melodias. 4 itens sem `CUSTOM_TONES`, 8 com.

### Marcação do escolhido: sub-rótulo `SoundChosen` ("Selecionado")
- Escolhido por ser o mais seguro em Menu2 nativo: funciona igual nos 63 ids com sons, MIP e AMOLED, sem bitmap nem `Drawable` de ícone (mesma decisão de "sem ícone de marcação" do menu Unidades, 06).
- **Não** usar `CheckboxMenu`/`CheckboxMenuItem`: a semântica é de múltipla escolha, o sistema alterna a caixa sozinho ao selecionar e haveria duas caixas marcadas até o código corrigir.
- **Não** prefixar o rótulo com "✓" ou "•": o glifo pode não existir nas fontes de menu de todos os aparelhos.
- Ao mudar a escolha: tirar o sub-rótulo do item antigo (`setSubLabel(null)` + `updateItem`) e pôr `SoundChosen` no novo (`setSubLabel` + `updateItem`). Se algum aparelho não aceitar `null`, usar `""` [testar: altura da linha não deve "pular"; se pular no simulador, avisar o designer].

### Foco inicial
- No item do som efetivo: `MenuUtil.focus(menu, índice do escolhido)` (índice na lista, **não** o id: ids 10–13 ficam nos índices 4–7). Se o escolhido é Sem som (índice 0), o `MenuUtil.focus` não chama `setFocus`, e o foco padrão já é o 1º item.

### Selecionar um item (START / toque; botão de cima onde o Menu2 nativo aceitar)
1. **Toca a prévia** do som (Sem som não toca nada). A prévia toca sempre, mesmo com `tonesOn` falso ou Não perturbe, porque é um pedido explícito (decisão 1.2.0); se o firmware silenciar mesmo assim, o aviso do submenu Sons já explicou. A prévia não vibra.
2. **Grava** a chave do evento, só se o id for diferente do efetivo atual.
3. **Move a marcação** `SoundChosen` para o item.
4. **Fica no menu** (não chama `popView`): o usuário experimenta vários sons em sequência e sai com BACK.
- Selecionar o item já marcado: toca a prévia de novo, não grava.
- Uma prévia por seleção, nada de timer. Melodias ≤ 1,2 s. Se o teste mostrar que `playTone` durante outro tom enfileira os sons [testar], ignorar a **prévia** (não a gravação) de uma seleção que chega antes de terminar a anterior, medindo com `System.getTimer()` contra a duração da melodia anterior.
- Sem prévia ao só mover o foco: o Menu2 não tem evento de foco (parecer), e o desenho do item não pode disparar som.

### BACK
Volta ao submenu Sons (que atualiza o sub-rótulo do evento no `onShow`). Nada é desfeito: a escolha já foi gravada no passo 2.

## Navegação

Classes de entrada da 00 (v1.1.0). vívoactive 5/6 não têm o item.

| Ação | 5 teclas sem toque (FR255/255s/255m, Instinct) | 5 teclas + toque (FR265, FR955/965, fēnix, epix…) | E + M + B + toque (Venu 3/3S, Approach S50/S70) | E + B + toque (Venu 4, Approach S72) |
|---|---|---|---|---|
| Abrir Sons | START em Ajustes → Sons | START ou toque no item | botão de cima ou toque | toque (ver nota) |
| Navegar nos menus | UP / DOWN | UP / DOWN ou swipe cima/baixo | swipe cima/baixo | swipe cima/baixo |
| Abrir o evento | START | START ou toque | botão de cima ou toque | toque (ver nota) |
| Escolher som (prévia + grava, fica) | START | START ou toque | botão de cima ou toque | toque (ver nota) |
| Voltar | BACK | BACK ou swipe para a direita | botão de baixo ou swipe para a direita | botão de baixo ou swipe para a direita |

- **Venu 4 / Approach S72 (E + B + toque):** no simulador, o botão de cima **não** seleciona dentro do Menu2 nativo (só o toque); já era assim na 1.1.0 em todos os menus do app. É o comportamento do sistema, não do app: a seleção nesses aparelhos é pelo toque [conferir no relógio real]. O app não intercepta a tecla para não divergir do resto do relógio.
- Nada depende de MENU, de UP/DOWN ou de toque isoladamente, exceto o caso acima, que segue o Menu2 nativo. O caminho só por botões é completo (FR255 e relógios com o toque desligado pelo usuário).
- Segurar UP nos Forerunner abre o MENU do sistema: esta tela não usa `onMenu`.

## Variações por aparelho
- **Menus nativos em todos**: fonte, altura da linha e cores são do sistema em cada tamanho (218 a 466 px). Nenhuma posição própria; nada muda entre MIP e AMOLED.
- **Lista de sons**: 8 itens com `CUSTOM_TONES` (FR165/255/265/955/965, fēnix 7, epix 2, MARQ 2, D2 Mach 1 e os que o relógio real confirmar), 4 nos demais.
- **218 (fr255s/sm), pior caso de largura, sem toque**: rótulos ≤ 14 e sub-rótulos ≤ 18 seguem os limites de Menu2 nativo; conferir DE/FR/IT no simulador fr255s (marcados `!!` na tabela).
- **Relógios com alto-falante** (Venu 3/4, fēnix 8, FR570/970): sem melodias próprias; os 3 tons do sistema saem como áudio pré-gravado [testar timbre].
- **FR165**: os `TONE_*` podem ficar mudos (relato do fórum) [testar]; se confirmar, o comandante decide se o padrão do FR165 vira melodia própria.

## Comportamento nos eventos (para referência; não é tela)
- Meta, recorde e medalha tocam o som escolhido do evento junto da animação (07), respeitando `tonesOn` e Não perturbe; "Sem som" = só a vibração (que segue o ajuste Vibração).
- Sem checagem de treino (app em primeiro plano).

## Strings

Pior caso 260×260 nos limites de Menu2 nativo (título ≤ 12, item ≤ 14, sub-rótulo ≤ 18), com conferência no 218 (fr255s). Nenhuma vai para background ou glance (sem `scope`).

| ID | Status | Posição | Limite | EN / PT / ES (sugestão; DE/FR/IT pela Localização) |
|---|---|---|---|---|
| `SetSounds` | **nova** | item de Ajustes **e** título do submenu Sons | ≤ 12 | "Sounds" / "Sons" / "Sonidos" |
| `SoundGoal` | **nova** | item do submenu **e** título do menu de escolha | ≤ 12 | "Goal" / "Meta" / "Meta" |
| `SoundBest` | **nova** | idem | ≤ 12 | "Record" / "Recorde" / "Récord" |
| `SoundMedal` | **nova** | idem | ≤ 12 | "Medal" / "Medalha" / "Medalla" |
| `SoundsMuted` | **nova** | item de aviso **e** sub-rótulo de Sons em Ajustes | ≤ 14 | "Tones off" / "Tons inativos" (13) / "Tonos apagados" (14) `!!` |
| `SoundsMutedSub` | **nova** | sub-rótulo do aviso | ≤ 18 | "Turn on in watch" / "Ative no relógio" (16) / "Actívalos en reloj" (18) `!!` |
| `SoundChosen` | **nova** | sub-rótulo do som escolhido | ≤ 18 | "Selected" / "Selecionado" / "Seleccionado" |
| `ToneNone` | **nova** | item / sub-rótulo | ≤ 14 | "No sound" / "Sem som" / "Sin sonido" |
| `ToneClassic` | **nova** | item / sub-rótulo | ≤ 14 | "Classic" / "Clássico" / "Clásico" |
| `ToneAlert` | **nova** | item / sub-rótulo | ≤ 14 | "Alert" / "Alerta" / "Alerta" |
| `ToneBird` | **nova** | item / sub-rótulo | ≤ 14 | "Bird" / "Pássaro" / "Pájaro" |
| `ToneFanfare` | **nova** (só usada com `CUSTOM_TONES`, mas existe em todos os builds) | item / sub-rótulo | ≤ 14 | "Fanfare" / "Fanfarra" / "Fanfarria" |
| `ToneDrop` | **nova** | item / sub-rótulo | ≤ 14 | "Drop" / "Gota" / "Gota" |
| `ToneVictory` | **nova** | item / sub-rótulo | ≤ 14 | "Victory" / "Vitória" / "Victoria" |
| `ToneBell` | **nova** | item / sub-rótulo | ≤ 14 | "Bell" / "Sino" / "Campana" |
| `SetAppSounds` | **removida** | — | — | sai quando o código deixar de usar (marcar `[REMOVE]` antes) |

Reutilizadas: `NotifStateOn`, `NotifStateOff` (sub-rótulo de Sons em Ajustes), `SettingsTitle`.

Notas para a Localização:
- `SoundGoal`/`SoundBest`/`SoundMedal` são o **evento**, lidos sob o título "Sons" (ex.: "Meta → Fanfarra"). Podem ter o mesmo texto de `OptGoal`, mas ficam em chaves próprias.
- `SoundsMuted` precisa dizer "os tons do relógio estão desligados", não "o app está mudo"; é a mesma palavra do ajuste "Tons" do sistema Garmin em cada idioma, se couber.
- Nomes dos sons: substantivos curtos, sem artigo; "Pássaro"/"Pájaro" corresponde a `TONE_CANARY` (canto curto).
- Total: 15 novas, 1 removida (≈ +0,3 KB no idioma carregado).
