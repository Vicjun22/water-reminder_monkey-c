# Publicação na Connect IQ Store — versão 1.0.0

Passo a passo para enviar o Water Reminder pelo portal de desenvolvedor da Garmin.
Os nomes dos campos podem variar um pouco conforme o portal for atualizado.

## Arquivos

| O quê | Onde |
|---|---|
| Pacote do app | `dist/WaterReminder-1.0.0.iq` (5 aparelhos; fora do git, gerado com a chave de desenvolvedor) |
| Textos da loja (EN, PT, ES) | `docs/store/listing.md` |
| Política de privacidade | `PRIVACY.md` (link: https://github.com/Vicjun22/water-reminder_monkey-c/blob/master/PRIVACY.md) |
| Ícone da loja | `docs/store/icon-500.png` |
| Imagem de destaque (opcional) | `docs/store/hero-1440x720.png` |
| Capturas de tela | `docs/store/screenshots/` (fr265, fr255, fr265-por) |

## Passo a passo

1. Acesse https://apps.garmin.com/developer e entre com a sua conta Garmin.
2. Clique em **Upload an App** (Enviar um app).
3. Envie `dist/WaterReminder-1.0.0.iq`. O portal lê do pacote o ID do app, os aparelhos, os idiomas e as permissões.
4. **Beta app:** marque esta opção para a primeira publicação. O app fica visível só para você; instale pela loja no seu relógio e teste (roteiro abaixo). Depois, no mesmo app, é só torná-lo público.
5. **Version:** `1.0.0`.
6. **App title:** `Water Reminder`.
7. **Description:** cole a descrição completa em inglês de `listing.md`.
8. **What's new:** cole as novidades da 1.0.0 em inglês.
9. **Category:** Health & Fitness (Saúde e Fitness).
10. **Icon / Hero image:** envie `icon-500.png` e, se houver o campo, `hero-1440x720.png`.
11. **Screenshots:** envie as do fr265 na ordem dos números (principal, adicionar, sequências, 7 dias, medalhas, estatísticas, glance). Se o portal permitir por aparelho, use as do fr255 para os Forerunner 255.
12. **Price:** Free (grátis).
13. **Support / Contact:** https://github.com/Vicjun22/water-reminder_monkey-c/issues (ou seu email, se preferir).
14. **Privacy policy:** o link do `PRIVACY.md` acima, se o portal pedir.
15. **Translations / Languages:** adicione Português e Español e cole as descrições e novidades de `listing.md` em cada um.
16. Revise e envie. A Garmin analisa o app antes de liberar (normalmente de algumas horas a poucos dias). Você recebe um email com o resultado.

## Roteiro do teste no relógio (beta)

Instale pela loja no relógio e confira:

- [ ] START curto abre Adicionar água; segurar START 1,5 s adiciona a garrafa favorita.
- [ ] DOWN (ou "Mais") abre Opções; BACK sai do app.
- [ ] Glance aparece na lista de resumos (adicione em Configurações → Aparência → Resumos, se não aparecer). Título não cortado.
- [ ] Um lembrete chega no intervalo configurado; o botão "+ garrafa" abre o app e soma.
- [ ] Com "Não perturbe" ligado, nenhum lembrete.
- [ ] Durante um treino, nenhum lembrete; ao terminar um treino ≥ 10 min, a pergunta pós-treino.
- [ ] Resumo da noite 1 h antes do fim dos lembretes (se a meta não foi batida).
- [ ] Virada da meia-noite com o app aberto.
- [ ] Conquistas: 5 páginas, seleção de barra.
- [ ] Complicação em um mostrador compatível (Face It ou mostrador Connect IQ que aceite complicações).
- [ ] Unidades: Automático segue o relógio; Métrico/Imperial trocam a exibição.

Anote qualquer problema (aparelho, tela, o que fez, o que aconteceu) e mande para a equipe.
