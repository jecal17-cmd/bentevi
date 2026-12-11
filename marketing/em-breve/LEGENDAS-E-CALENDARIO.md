# BENTEVI — Campanha "Em breve"

**Conceito:** mostrar o mistério, nunca a resposta. Cada peça faz uma pergunta que só o jogo responde.
**Assinatura:** *O pássaro viu tudo.* · **Cor:** sépia com um único acento amarelo (#f2c230), o peito do bem-te-vi.
**Spoilers evitados:** a menina de 1899, o chá do esquecimento, o confessionário, a carta do coronel e os finais de capítulo ficaram de fora. O bilhete de Lúcia (post 03) e o telegrama (post 05) são do prólogo, os primeiros minutos de jogo.

## Calendário (agendado no publicador do Instagram)

Os posts do feed são publicados sozinhos pelo publicador do repositório `feira-viva` (`docs/marketing/instagram/publicador/calendario.json`), às 20h:

| Data | Post | Arquivo |
|---|---|---|
| 13/12 | Reel teaser (capa: s1) | `reels/bentevi-teaser-em-breve.mp4` |
| 17/12 | Carrossel 01 + 07 | `feed/01_...`, `feed/07_...` |
| 20/12 | 02 Toda foto mostra o mesmo dia | `feed/02_...` |
| 23/12 | 03 O bilhete de 1899 | `feed/03_...` |
| 27/12 | 05 Você resolveria? | `feed/05_...` |
| 03/01 | 04 31 mineiros | `feed/04_...` |
| 06/01 | 06 Os relógios | `feed/06_...` |

Stories, para postar à mão no mesmo dia: s1 com o Reel (13/12), s4 com o carrossel (17/12), s2 com o post 02 (20/12), s3 com o post 06 (06/01).

Versão horizontal do teaser (YouTube, Steam, apresentações): `youtube/bentevi-teaser-em-breve-16x9.mp4`, 1920x1080, mesma narração e legendas; gerada por `fonte/teaser_horizontal.py`.

Capas da loja e do canal: `play/feature-graphic*_1024x500.png` (Google Play), `play/capa-youtube*_2560x1440.png`.

## Legendas

**Reel teaser**
Toda foto que ela revela mostra o mesmo dia: 14 de agosto de 1899. E ela pode entrar nelas. 🐦 BENTEVI, um jogo de mistério e quebra-cabeças da Bentevi Apps. Em breve. 🔊 Ouça com som.

**01 · O pássaro viu tudo**
Minas Gerais, 1924. Uma estação vazia, um casarão fechado há 25 anos e um bem-te-vi que não para de olhar pra você. BENTEVI chega em breve. Ative as notificações para não perder. 🐦

**02 · Toda foto mostra o mesmo dia**
Lúcia Vaz fotografa a estação em 1924. Quando revela a chapa, a foto mostra 1899. Sempre o mesmo dia. E ela pode entrar nela. 📷 O que você mudaria no passado?

**03 · O bilhete de 1899**
Ela veio investigar um casarão. Encontrou um bilhete de trem de 25 anos atrás com o próprio nome. Passageira: Lúcia Vaz, 7 anos. 🎫 Teoria nos comentários: o que aconteceu com ela?

**04 · 31**
31 mineiros. Um mesmo dia. E ninguém na cidade se lembra por quê. ⛏️ BENTEVI, um jogo de mistério e quebra-cabeças. Em breve.

**05 · Você resolveria?**
Quebra-cabeça nº 1 🧩 O telegrama diz que o apito repete o sino da matriz. Mas o sino não toca há 25 anos. Como você descobriria o sinal? Resposta só no jogo. Chute nos comentários. 👇

**06 · Os relógios**
Há 25 anos ninguém dá corda nos relógios desta casa. Em 1899 eles ainda andavam. ⏳ Volte no tempo e descubra o que aconteceu ali. BENTEVI, em breve.

**07 · Fotografe. Revele. Entre.**
Uma câmera, chapas de vidro e uma câmara escura. Em BENTEVI, cada foto é uma porta para 1899, e o que você muda lá muda o presente. 🕯️ Em breve.

**Stories**
- s1: link para o perfil + "Em breve".
- s2: adesivo de enquete "Entraria / Nem pensar".
- s3: adesivo de contagem regressiva com lembrete (defina a data quando houver).
- s4: pôster, com o adesivo "Compartilhar".

**Hashtags (até 5):** `#bentevi #jogodemisterio #escaperoom #jogosindie #feitonobrasil`

## Fontes do material
- Arte e sons: do próprio jogo (`assets/art`, `assets/audio`).
- Imagens novas: Gemini (pôster da mão com a chapa; câmera nos trilhos), em `extra/`.
- Narração: ElevenLabs, voz "Bruna Costa", modelo eleven_v4, em `audio/narracao.mp3` (a palavra "Bem-te-vi" foi gerada à parte e encaixada no lugar de "Bentevi").
- Scripts que montaram as peças e o teaser: `fonte/` (Playwright + ffmpeg).
