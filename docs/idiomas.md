# Idiomas

Desde o pacote de idiomas: português (original), inglês, chinês simplificado e tradicional, japonês e coreano.

## Como funciona
- O texto em português escrito no código é a chave de tradução. Não existe tabela de IDs.
- As traduções ficam em `locale/<idioma>.po` (formato gettext, aceito por qualquer ferramenta de tradução).
- Na primeira abertura, o jogo segue o idioma do aparelho. Se o jogo não tiver o idioma do aparelho, usa o inglês. O jogador troca o idioma em Configurações, no botão "Idioma · Language".
- Labels e botões traduzem sozinhos. Textos montados com números ou nomes passam por `I18n.f("molde %d", [n])` (`scripts/game/i18n.gd`). Traduza o molde, nunca o texto já montado.
- Imagens com texto pintado têm versão `<nome>_en.jpg`. Ela vale para todos os idiomas fora do português. Uma versão própria de um idioma (`<nome>_ja.jpg`) tem prioridade.
- Fontes: a Crimson Text cobre o alfabeto latino. Chinês, japonês e coreano usam a Noto Serif CJK recortada (`assets/fonts/cjk/`).
- Chinês e japonês quebram a linha em qualquer caractere; os outros idiomas, entre palavras.

## Ao escrever ou mudar texto
1. Escreva em português no código, como sempre.
2. `python3 tools/extrair_textos.py`: atualiza `locale/bentevi.pot` e mostra o que falta em cada idioma. Se um texto saiu do código, a tradução dele fica guardada como obsoleta (`#~`) e volta sozinha se o texto voltar.
3. Traduza os `msgstr` vazios. Os `%s`/`%d` precisam ficar iguais e na mesma ordem (o script confere).
4. Nos mineiros, mantenha o formato `Nome, idade, ofício`, com vírgula e espaço (a ficha do nome divide o texto por eles).
5. Se mudar texto em chinês, japonês ou coreano: `python3 tools/recortar_fonte_cjk.py /pasta/com/os/tgz` (instruções no topo do script), senão caracteres novos saem em branco.
6. `godot --headless -s tests/run_tests.gd`: o teste de idiomas falha se faltar tradução de item, dica, vista ou capítulo.

## Decisões de tradução
- Nomes próprios ficam no alfabeto latino em todos os idiomas, porque aparecem pintados na arte (relógios, fita, giz).
- "Bem-te-vi" fica como nome do pássaro em todos os idiomas (é a marca).
- "Saudades eternas" vira "Forever missed", a frase da fita em inglês. Nos idiomas asiáticos, aparece "Forever missed" com a tradução entre parênteses, porque a imagem mostra a fita em inglês.
- O cadeado L-E-T-E usa as iniciais em latim e funciona em qualquer idioma. A receita mostra o nome popular das ervas no idioma do jogador.
- Telegrama: "PT" vira "STOP". No japonês, o telegrama está em katakana, como os telegramas da época.
- Capturas para conferir: `godot -- --smoke --shots=/pasta --lang=ja` (precisa de tela; em servidor, `xvfb-run`).
