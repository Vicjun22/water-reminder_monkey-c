# Ampliação de aparelhos e idiomas — Water Reminder

Parecer do especialista Connect IQ (2026-12-09), com dados do SDK 9.3.0 e dos 180 aparelhos instalados no SDK Manager (`%APPDATA%\Garmin\ConnectIQ\Devices\<id>\compiler.json` / `simulator.json`, `bin\projectInfo.xml`, `doc\Toybox`). **[certo]** = consta nos arquivos do SDK; **[testar]** = só simulador ou relógio confirmam.

## 1. Aparelhos elegíveis (watch-app + glance, API ≥ 5.0) — 76 ids

Teclas: E = enter/START, U = up, D = down, M = menu, (seg) = menu por segurar, B = back. Mem = KB app / background / glance. Glance = área útil.

| id | Nome | Tela | Resolução | Tipo | Cores | Touch | Teclas | API | Mem | Ícone | Glance |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `approachs50` | Approach S50 | redonda | 390×390 | AMOLED | 65k | sim | E,M(seg),B | 5.1.0 | 768/64/64 | 56 | 260×141 |
| `approachs7042mm` | Approach S70 42mm | redonda | 390×390 | AMOLED | 65k | sim | E,M,B | 5.1.0 | 768/64/64 | 60 | 248×103 |
| `approachs7047mm` | Approach S70 47mm | redonda | 454×454 | AMOLED | 65k | sim | E,M,B | 5.1.0 | 768/64/64 | 70 | 274×103 |
| `approachs7243mm` | Approach S72 43mm | redonda | 416×416 | AMOLED | 65k | sim | E,B | 6.0.3 | 768/64/64 | 60 | 292×130 |
| `approachs7247mm` | Approach S72 47mm | redonda | 454×454 | AMOLED | 65k | sim | E,B | 6.0.3 | 768/64/64 | 65 | 318×150 |
| `d2airx10` | D2 Air X10 | redonda | 416×416 | AMOLED | 65k | sim | E,M(seg),B | 5.0.0 | 768/64/64 | 70 | 288×133 |
| `d2mach1` | D2 Mach 1 | redonda | 416×416 | AMOLED | 65k | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 60 | 274×103 |
| `d2mach2` | D2 Mach 2 | redonda | 454×454 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 65 | 349×130 |
| `d2mach2pro` | D2 Mach 2 Pro | redonda | 454×454 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 65 | 349×130 |
| `descentg2` | Descent G2 | redonda | 390×390 | AMOLED | 65k | sim | E,U,M(seg),D,B | 5.1.0 | 768/64/64 | 60 | 248×103 |
| `descentmk343mm` | Descent Mk3 43mm / Mk3i 43mm | redonda | 390×390 | AMOLED | 65k | sim | E,U,M(seg),D,B | 5.1.0 | 768/64/64 | 60 | 248×103 |
| `descentmk351mm` | Descent Mk3i 51mm | redonda | 454×454 | AMOLED | 65k | sim | E,U,M(seg),D,B | 5.1.0 | 768/64/64 | 60 | 312×103 |
| `enduro3` | Enduro 3 | redonda | 280×280 | MIP | 64 | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 40 | 217×88 |
| `enduro4` | Enduro 4 | redonda | 280×280 | MIP | 64 | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 40 | 216×88 |
| `fr165` | Forerunner 165 | redonda | 390×390 | AMOLED | 65k | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 54 | 261×124 |
| `fr165m` | Forerunner 165 Music | redonda | 390×390 | AMOLED | 65k | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 54 | 261×124 |
| `fr170` | Forerunner 170 | redonda | 390×390 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 54 | 257×125 |
| `fr170m` | Forerunner 170 Music | redonda | 390×390 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 54 | 257×125 |
| `fr255` ★ | Forerunner 255 | redonda | 260×260 | MIP | 64 | não | E,U,M(seg),D,B | 5.2.0 | 512/64/64 | 40 | 176×93 |
| `fr255m` ★ | Forerunner 255 Music | redonda | 260×260 | MIP | 64 | não | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 40 | 176×93 |
| `fr255s` | Forerunner 255s | redonda | 218×218 | MIP | 64 | não | E,U,M(seg),D,B | 5.2.0 | 512/64/64 | 40 | 140×79 |
| `fr255sm` | Forerunner 255s Music | redonda | 218×218 | MIP | 64 | não | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 40 | 140×79 |
| `fr265` ★ | Forerunner 265 | redonda | 416×416 | AMOLED | 65k | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 60 | 275×120 |
| `fr265s` | Forerunner 265s | redonda | 360×360 | AMOLED | 65k | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 60 | 240×104 |
| `fr57042mm` | Forerunner 570 42mm | redonda | 390×390 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 54 | 257×113 |
| `fr57047mm` | Forerunner 570 47mm | redonda | 454×454 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 65 | 299×130 |
| `fr70` | Forerunner 70 | redonda | 390×390 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 54 | 257×125 |
| `fr955` | Forerunner 955 / Solar | redonda | 260×260 | MIP | 64 | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 40 | 176×93 |
| `fr965` | Forerunner 965 | redonda | 454×454 | AMOLED | 65k | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 65 | 299×148 |
| `fr970` | Forerunner 970 | redonda | 454×454 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 65 | 299×130 |
| `instinct3amoled45mm` | Instinct 3 AMOLED 45mm | redonda + subtela | 390×390 | AMOLED | 65k | não | E,U,M(seg),D,B | 6.0.2 | 768/64/64 | 60 | 320×99 |
| `instinct3amoled50mm` | Instinct 3 AMOLED 50mm | redonda + subtela | 416×416 | AMOLED | 65k | não | E,U,M(seg),D,B | 6.0.2 | 768/64/64 | 60 | 346×106 |
| `instinct3solar45mm` | Instinct 3 Solar / Solar Tactical 45mm… | semi-oct. + subtela | 176×176 | MIP | mono | não | E,U,M(seg),D,B | 6.0.2 | 128/32/32 | 62 | 164×61 |
| `instinctcrossoveramoled` | Instinct Crossover AMOLED | redonda | 390×390 | AMOLED | 65k | não | E,U,M(seg),D,B | 6.0.2 | 768/64/64 | 38 | 340×92 |
| `instincte40mm` | Instinct E 40mm | semi-oct. + subtela | 166×166 | MIP | mono | não | E,U,M(seg),D,B | 6.0.2 | 128/32/32 | 52 | 154×61 |
| `instincte45mm` | Instinct E 45mm | semi-oct. + subtela | 176×176 | MIP | mono | não | E,U,M(seg),D,B | 6.0.2 | 128/32/32 | 62 | 164×61 |
| `marq2` | MARQ (Gen 2) Athlete / Adventurer / Ca… | redonda | 390×390 | AMOLED | 65k | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 60 | 248×103 |
| `marq2aviator` | MARQ (Gen 2) Aviator | redonda | 390×390 | AMOLED | 65k | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 60 | 248×103 |
| `marq3` | MARQ (Gen 3) Athlete / Adventurer / Av… | redonda | 454×454 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 65 | 349×130 |
| `venu2` | Venu 2 | redonda | 416×416 | AMOLED | 65k | sim | E,M(seg),B | 5.0.0 | 768/64/64 | 70 | 288×133 |
| `venu2plus` | Venu 2 Plus | redonda | 416×416 | AMOLED | 65k | sim | E,M(seg),B | 5.0.0 | 768/64/64 | 70 | 288×133 |
| `venu2s` | Venu 2S | redonda | 360×360 | AMOLED | 65k | sim | E,M(seg),B | 5.0.0 | 768/64/64 | 61 | 249×115 |
| `venu3` | Venu 3 | redonda | 454×454 | AMOLED | 65k | sim | E,M(seg),B | 5.2.0 | 768/64/64 | 70 | 303×164 |
| `venu3s` | Venu 3S | redonda | 390×390 | AMOLED | 65k | sim | E,M(seg),B | 5.2.0 | 768/64/64 | 70 | 260×141 |
| `venu441mm` | Venu 4 41mm | redonda | 390×390 | AMOLED | 65k | sim | E,B | 6.0.3 | 768/64/64 | 54 | 274×128 |
| `venu445mm` | Venu 4 45mm / D2 Air X15 | redonda | 454×454 | AMOLED | 65k | sim | E,B | 6.0.3 | 768/64/64 | 65 | 318×150 |
| `venusq2` | Venu Sq 2 | retangular | 320×360 | AMOLED | 65k | sim | E,M(seg),B | 5.0.0 | 768/64/64 | 40 | 254×114 |
| `venusq2m` | Venu Sq 2 Music | retangular | 320×360 | AMOLED | 65k | sim | E,M(seg),B | 5.0.0 | 768/64/64 | 40 | 254×114 |
| `venux1` | Venu X1 | retangular | 448×486 | AMOLED | 65k | sim | E,B | 6.0.3 | 768/64/64 | 65 | 314×150 |
| `epix2` | epix (Gen 2) / quatix 7 Sapphire | redonda | 416×416 | AMOLED | 65k | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 60 | 274×103 |
| `epix2pro42mm` | epix Pro (Gen 2) 42mm | redonda | 390×390 | AMOLED | 65k | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 60 | 248×103 |
| `epix2pro47mm` | epix Pro (Gen 2) 47mm / quatix 7 Pro | redonda | 416×416 | AMOLED | 65k | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 60 | 274×103 |
| `epix2pro51mm` | epix Pro (Gen 2) 51mm / D2 Mach 1 Pro … | redonda | 454×454 | AMOLED | 65k | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 60 | 312×103 |
| `fenix7` | fēnix 7 / quatix 7 | redonda | 260×260 | MIP | 64 | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 40 | 171×63 |
| `fenix7pro` | fēnix 7 Pro | redonda | 260×260 | MIP | 64 | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 40 | 171×63 |
| `fenix7pronowifi` | fēnix 7 Pro - Solar Edition (no Wi-Fi) | redonda | 260×260 | MIP | 64 | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 40 | 171×63 |
| `fenix7s` | fēnix 7S | redonda | 240×240 | MIP | 64 | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 40 | 151×63 |
| `fenix7spro` | fēnix 7S Pro | redonda | 240×240 | MIP | 64 | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 40 | 151×63 |
| `fenix7x` | fēnix 7X / tactix 7 / quatix 7X Solar … | redonda | 280×280 | MIP | 64 | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 40 | 191×63 |
| `fenix7xpro` | fēnix 7X Pro | redonda | 280×280 | MIP | 64 | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 40 | 191×63 |
| `fenix7xpronowifi` | fēnix 7X Pro - Solar Edition (no Wi-Fi) | redonda | 280×280 | MIP | 64 | sim | E,U,M(seg),D,B | 5.2.0 | 768/64/64 | 40 | 191×63 |
| `fenix843mm` | fēnix 8 43mm | redonda | 416×416 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 60 | 325×122 |
| `fenix847mm` | fēnix 8 47mm / 51mm / tactix 8 47mm / … | redonda | 454×454 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 65 | 349×130 |
| `fenix8pro47mm` | fēnix 8 Pro 47mm / 51mm / MicroLED / q… | redonda | 454×454 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 65 | 349×130 |
| `fenix8solar47mm` | fēnix 8 Solar 47mm | redonda | 260×260 | MIP | 64 | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 40 | 198×81 |
| `fenix8solar51mm` | fēnix 8 Solar 51mm / tactix 8 Solar 51mm | redonda | 280×280 | MIP | 64 | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 40 | 217×88 |
| `fenix943mm` | fēnix 9 43mm | redonda | 416×416 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 60 | 320×120 |
| `fenix947mm` | fēnix 9 47mm / 51mm | redonda | 454×454 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 65 | 349×130 |
| `fenix9pro43mm` | fēnix 9 Pro 43mm | redonda | 416×416 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 60 | 320×130 |
| `fenix9pro47mm` | fēnix 9 Pro 47mm | redonda | 454×454 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 65 | 349×130 |
| `fenix9pro51mm` | fēnix 9 Pro 51mm | redonda | 466×466 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 65 | 359×130 |
| `fenix9prosolar47mm` | fēnix 9 Pro Solar 47mm | redonda | 260×260 | MIP | 64 | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 40 | 199×81 |
| `fenix9prosolar51mm` | fēnix 9 Pro Solar 51mm | redonda | 280×280 | MIP | 64 | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 40 | 216×88 |
| `fenixe` | fēnix E | redonda | 416×416 | AMOLED | 65k | sim | E,U,M(seg),D,B | 6.0.3 | 768/64/64 | 60 | 325×122 |
| `vivoactive5` ★ | vívoactive 5 | redonda | 390×390 | AMOLED | 65k | sim | E,M(seg),B | 5.2.0 | 768/64/64 | 56 | 260×141 |
| `vivoactive6` ★ | vívoactive 6 | redonda | 390×390 | AMOLED | 65k | sim | E,B | 6.0.3 | 768/64/64 | 54 | 274×146 |
Notas: Approach S70 tem MENU como tecla própria; Venu X1, vívoactive 6, Venu 4 e Approach S72 só têm E e B; `getSubscreen()` só existe nos Instinct monocromáticos (nos Instinct 3 AMOLED deve devolver null **[testar]**); aparelhos API 6 têm `fontScale` de 0,8 a 1,4.

## 2. Grupos por esforço

**(a) Só id + ícone + linha no `monkey.jungle`** (sons, lado dos pontos)
- a1, resolução e entrada já validadas: 260 MIP touch (fr955, fenix7 ×3, fenix8solar47mm, fenix9prosolar47mm); 390 AMOLED (fr165/m, fr170/m, fr70, fr57042mm, epix2pro42mm, marq2/aviator, venu3s, venu441mm); 416 AMOLED (epix2, epix2pro47mm, d2mach1, fenix843mm, fenix943mm, fenix9pro43mm, fenixe, approachs7243mm); AMOLED sem touch com 5 teclas (instinctcrossoveramoled, instinct3amoled45/50mm).
- a2, resolução nova, conferir visualmente: 454 (fr965, fr970, fr57047mm, epix2pro51mm, fenix847mm, fenix8pro47mm, fenix947mm, fenix9pro47mm, marq3, d2mach2/pro, venu3, venu445mm, approachs7247mm); 466 (fenix9pro51mm); 360 (fr265s); 280 MIP (fenix7x ×3, enduro3/4, fenix8solar51mm, fenix9prosolar51mm); 240 MIP (fenix7s, fenix7spro); **218 MIP sem touch (fr255s, fr255sm) = novo pior caso de texto**, fr255s com 512 KB.
- a3, exigem `minApiLevel` 5.1.0: approachs50, approachs7042/47mm, descentg2, descentmk343mm, descentmk351mm.

**(b) Ajuste de layout**
- Venu X1 (retangular 448×486, E/B, touch): progresso adequado a tela retangular por `screenShape == SCREEN_SHAPE_RECTANGLE` (capacidade, não id); rever posições da principal, Conquistas e picker. ≈ +1–2 KB.
- Instinct 3 Solar / Instinct E (semi-octagonal, 1 bit, subtela, sem touch, 128/32/32 KB): paleta monocromática por anotação de build `mono`, layout com `getSubscreen()`, variantes mono de anel, animações, medalhas, calendário e glance. ≈ +3–6 KB; app ≈ 50–55% de 128 KB. Esforço alto.

**(c) Inviáveis ou caros**
- API 5.0 (venu2, venu2plus, venu2s, venusq2/m, d2airx10): sem `Toybox.Notifications` (5.1) → sem lembretes; só `requestApplicationWake`. Não recomendado.
- API 3.x com glance (27 aparelhos: fēnix 6, FR245/745/945, FR55, MARQ 1, Instinct 2, Descent Mk2/G1, Enduro): sem notificações nem complicação, 96–128 KB de app, 32 KB de background. Outro produto.
- Sem glance/antigos, Edge e portáteis: fora do escopo.

## 3. Mudanças no código e memória
- Grupo (a): `<iq:product>` por id; ícones em pastas **por tamanho** (38, 52, 54, 56, 60, 61, 62, 65, 70: `resources-icon60/…` apontadas no jungle com `<id>.resourcePath`), mantendo `ComplicationIcon` nos overrides; `dots_right`/padrão e sons por família no jungle (sons só onde `playTone` funciona **[testar]**); conferir fontes e traços em 454/466 e textos em 218. Memória: desprezível (pico ≈ 60–63 KB = 8% de 768 KB, 12% de 512 KB).
- Venu X1: um ramo de desenho retangular na MainView e ajustes nas Conquistas.
- Instinct mono: tudo por anotação `mono`, medir "Peak" a cada função nova.
- API 5.0: isolar `import Toybox.Notifications` por anotação; fluxo alternativo de lembrete. Não recomendado.

## 4. `minApiLevel`
- **5.2.0 → 5.1.0: recomendado.** +6 aparelhos (Approach S50/S70, Descent G2/Mk3). Tudo o que usamos é ≤ 5.1 (`Notifications` 5.1.0, `Menu2.setFooter` 5.1.0 com `has`, `Complications` 4.2.0, `doNotDisturb` 2.1.0). Compilar com `-l 3 -w` confirma.
- → 5.0.0 ou 3.x: não recomendado (sem notificações).

## 5. Idiomas
- 36 códigos no SDK: ara, bul, ces, dan, deu, dut, eng, est, fin, fre, gre, heb, hrv, hun, ind, ita, jpn, kor, lav, lit, nob, pol, por, ron, rus, slo, slv, spa, swe, tha, tur, ukr, vie, zhs, zht, zsm. Os 76 aparelhos têm todos (exceções: d2airx10 sem os asiáticos; instinctcrossoveramoled sem vie).
- Fontes vêm do firmware no idioma ativo (usamos só `FONT_*`); `FONT_NUMBER_*` só com dígitos (ok).
- Riscos: CJK e tailandês com altura de fonte diferente nas linhas apertadas **[testar]**; árabe e hebraico (RTL) sem garantia de bidi em `drawText`, risco alto; alemão/francês 20–35% mais longos que o inglês (limites 12/14/32 estouram, ex.: "Einstellungen"); `fontScale` 1,4; **plurais**: a regra `n == 1` está errada para eslavos, bálticos e árabe → frases sem concordância ("Sequência: 5 d") ou chave `…Few` com regra numérica genérica; limites por caractere não valem para CJK (validar em pixels).
- Memória: strings de todos os idiomas vão no PRG; `loadResource` carrega só o ativo **[medir]**; ≈ 6,5 KB de XML por idioma.
- Ordem recomendada: (1) deu, fre, ita; (2) dut, pol, ces, swe, dan, nob, fin (eslavos depois de resolver plurais); (3) rus, ukr, jpn, kor, zht, zhs; (4) por último ou não fazer: ara, heb, tha. Cada idioma com revisão nativa.

## 6. Recomendação priorizada
1. **Lote 1:** fr965, fr970, fr165/165m, fr57042mm/47mm, fr955, fr265s, venu3/venu3s, venu441mm/445mm, fenix7 (8 ids), fenix843mm/847mm/8pro47mm, fenix8solar47mm/51mm, epix2 (4 ids), fr255s/fr255sm.
2. **Lote 2:** marq2, marq2aviator, marq3, d2mach1/2/2pro, enduro3/4, fenix9 (7 ids), fenixe, fr170/170m, fr70, approachs72 (2), instinctcrossoveramoled, instinct3amoled (2).
3. **Lote 3:** `minApiLevel` 5.1.0 + approachs50, approachs70 (2), descentg2, descentmk343mm, descentmk351mm.
4. **Lote 4:** Venu X1 (layout retangular).
5. **Lote 5 (opcional):** Instinct 3 Solar e Instinct E (mono + subtela).
6. **Não fazer:** API 5.0 e 3.x.

**Validação por representantes** (em vez de 70 ids): fr255s (218, sem touch, 512 KB), fenix7s (240), fenix7 (260 touch), fenix7x (280), fr265s (360), fr165 (390, 5 teclas), venu3s (390, E/M/B), venu441mm (390, E/B), epix2 (416), fr965 (454, 5 teclas), venu3 (454, E/M/B), venu445mm (454, E/B), fenix9pro51mm (466), instinctcrossoveramoled (AMOLED sem touch), approachs7042mm (MENU próprio). Roteiro: compilar todos com `-l 3 -w`; testes em fr255s e venu445mm; navegação completa; pontos de página; glance na área real; eventos de background; complicação; 3 idiomas e `fontScale` 1,4; "Peak" no fr255s e no 466.

Só no relógio real: `playTone` por modelo, filtro de treino e DND, toque desligado pelo usuário em fēnix/FR com touch, subtela virtual do Instinct 3 AMOLED.
