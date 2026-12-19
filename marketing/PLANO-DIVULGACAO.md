# BENTEVI · Plano de divulgação no mercado gamer (dez/2026)

**Objetivo agora:** ter pelo menos 20 testadores inscritos no teste fechado da Google Play por 14 dias seguidos (a regra pede 12; a folga cobre quem sai antes). **Objetivo seguinte:** imprensa e lista de desejos da Steam (meta do plano: 10 mil no lançamento).

## 1. Antes de postar (pré-requisitos, só você faz)
1. **Play Console:** criar o teste fechado e a lista de testadores por **Grupo do Google** (quem entra no grupo vira testador, sem você digitar e-mails). Copiar o link de inscrição: `https://play.google.com/apps/testing/com.benteviapps.bentevi`.
2. **Link na bio** do Instagram: uma página simples com os dois links (grupo + inscrição). Pode ser o próprio presskit publicado ou um Linktree.
3. **E-mail de imprensa** (ex.: um Gmail só do jogo). Ele entra no presskit (`marketing/presskit/fonte/textos_presskit.py`, campo `email`).
4. Legendas com os links já trocados (`marketing/teste/<idioma>/LEGENDAS.md`): grupo https://groups.google.com/g/testadores-bentevi e inscrição https://play.google.com/apps/testing/com.benteviapps.bentevi.

## 2. Onde buscar testadores (ordem de rendimento)
| Canal | Por que funciona | Idioma |
|---|---|---|
| **r/AndroidClosedTesting** e grupos de troca de testes (Testers Community, grupos do Google de "12 testers") | Gente que entra justamente para cumprir os 14 dias, quase sempre em troca de testar o seu jogo de volta | EN |
| **Instagram** (Reel + 4 posts + stories desta campanha) | Já tem o primeiro Reel publicado; o público que viu o teaser é o mais fácil de converter | PT, depois EN |
| **Grupos de WhatsApp e família/trabalho** | 12 pessoas conhecidas resolvem a regra; peça que não desinstalem por 14 dias | PT |
| **r/AndroidGaming, r/puzzlevideogames, r/playmygame, r/IndieGaming** | Público do gênero; respeite as regras de autopromoção de cada um (em geral 1 post por semana, com conversa nos comentários) | EN |
| **r/rustylake e fãs de escape room surreal** | Público exato do jogo; só poste se as regras do grupo permitirem divulgação | EN |
| **Discords de dev indie** (canal "looking for testers"/"share your game") | Troca de teste entre devs | EN |
| **Japão:** X com `#脱出ゲーム #謎解き #インディーゲーム` | O Japão é o maior mercado de jogos de fuga no celular; vale o investimento | JA |
| **Coreia:** X, comunidades de indie game e `#방탈출게임` | Gênero popular; pouca concorrência em coreano | KO |
| **Taiwan/Hong Kong:** Bahamut (巴哈姆特) e Facebook | Chinês tradicional; Google Play funciona | ZH-TW |
| **Chinês simplificado:** Singapura, Malásia e comunidades no exterior | Na China continental não há Google Play: lá, só a versão web | ZH-CN |

## 3. Calendário sugerido (Instagram às 20h; demais redes no mesmo dia)
| Data | Peça | Arquivo |
|---|---|---|
| 18/12 | Reel "Procuram-se testadores" + story s1 | `reels/bentevi-testadores-pt-vertical.mp4` |
| 19/12 | Post 04 "Como virar testador" (fixar no perfil) + story s2 | `pt/feed/04_...` |
| 21/12 | Post 02 "Fotografe. Revele. Entre." | `pt/feed/02_...` |
| 22/12 | Reddit (EN) + Discord + r/AndroidClosedTesting | `en/horizontal/h1_...` |
| 26/12 | Post 03 "Quebra-cabeças de dedução" | `pt/feed/03_...` |
| 28/12 | X em japonês e coreano | `ja|ko/horizontal/h1_...` |
| 30/12 | Post 01 "Procuram-se testadores" (reforço) | `pt/feed/01_...` |
| Toda semana | Contar os testadores; repostar quem marcou o jogo | — |

A campanha "Em breve" agendada (20/12, 23/12, 27/12, 03/01, 06/01) continua: as peças desta campanha entram nos dias livres.

## 4. Imprensa e criadores (quando o teste estiver rodando)
Mande o release curto do idioma (`presskit/site/release-<idioma>.txt`) + link do presskit. Um e-mail por veículo, com o nome do jornalista quando houver.
- **Brasil:** Jovem Nerd, IGN Brasil, Voxel (TecMundo), GameBlast, The Enemy; criadores de jogos mobile e de terror/mistério no YouTube e TikTok. Ângulo: "jogo brasileiro sobre a história das minas de Minas Gerais".
- **Inglês (mobile):** Pocket Gamer (tem página de envio para desenvolvedores), Droid Gamers, Android Police, GamingonPhone. **Aventura/puzzle:** Adventure Game Hotspot.
- **Japão:** 4Gamer, Famitsu App, AppBank, Game*Spark (envio por formulário, release em japonês).
- **Coreia:** Inven, ThisIsGame, GameMeca.
- **Taiwan:** GNN (Bahamut).
- Ferramenta para distribuir cópias a criadores quando houver Steam: Keymailer ou Lurkit.

## 5. Festivais e datas (confirmar no site de cada um antes de enviar)
| Evento | Data | O que fazer |
|---|---|---|
| **BIG Festival (gamescom latam)** | inscrições até **15/01/2027**, grátis; evento 22–25/04/2027, São Paulo | Inscrever já: é o maior festival indie da América Latina e o jogo é brasileiro |
| **Steam Next Fest de junho/2027** | inscrição até 25/04/2027; festival 14–21/06/2027 (a edição de fevereiro foi cancelada pela Valve) | Exige página da Steam publicada e demo; a demo não pode ser conteúdo já lançado |
| Página da Steam ("em breve") | o quanto antes | Lista de desejos só cresce com a página no ar; a meta é 10 mil |
| BitSummit (Kioto), BIC Festival (Busan), Tokyo Game Show (área indie) | inscrições em geral no 1º semestre | Bons para JA e KO; verificar prazos de 2027 |

## 6. Medir
- Testadores ativos no Play Console (meta: 20 em 14 dias).
- Alcance e salvamentos do Reel e do post 04 (salvamento = intenção de entrar).
- Cliques no link da bio.
- Respostas da imprensa e inscrições aceitas.

## Arquivos desta campanha
- Peças: `marketing/teste/<idioma>/{feed,stories,horizontal}/` (pt, en, ja, ko, zh_CN, zh_TW).
- Legendas e textos de post: `marketing/teste/<idioma>/LEGENDAS.md`.
- Reels 9:16 e 16:9: pasta `divulgacao/reels/` do projeto (fora do repositório pelo tamanho).
- Presskit: `marketing/presskit/site/` (pronto para publicar em `/presskit/` do gh-pages) e zips completos com vídeos na pasta `divulgacao/presskit/` do projeto.
- Scripts: `marketing/teste/fonte/` e `marketing/presskit/fonte/` (mudar texto → rodar de novo).

## Fontes consultadas
- Regra dos 12 testadores por 14 dias: https://support.google.com/googleplay/android-developer/answer/14151465
- Steam Next Fest junho/2027: https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/june_2027
- Cancelamento da Next Fest de fevereiro/2027: https://insider-gaming.com/steam-cancels-next-fest-february-2027/
- BIG Festival 2027: https://gamesbeat.com/gamescom-latam-opens-speaker-call-and-free-indie-game-submissions-for-2027/
- Como contar à Pocket Gamer sobre seu jogo: https://www.pocketgamer.com/features/developers-how-to-tell-pocket-gamer-and-appspy-about-your-game
