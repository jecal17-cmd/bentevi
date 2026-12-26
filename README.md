# BENTEVI — O pássaro viu tudo

Protótipo jogável do **prólogo**, dos **Capítulos 1 a 5** e do **Epílogo** de BENTEVI, um jogo de quebra-cabeças e suspense em estilo *escape room*, da Bentevi Apps.

> Minas Gerais, 1924. Lúcia Vaz, perita de seguros, chega a uma estação vazia. Toda foto que ela revela mostra o lugar como era em 14 de agosto de 1899 — e ela pode entrar nelas.

**Jogar no navegador:** https://jecal17-cmd.github.io/bentevi/ (funciona no celular, deitado)

## O que tem nesta versão (0.10.3)

- **Mais jogos** no menu principal: os outros jogos da Bentevi Apps, em cartões, com link da Quitanda Zen na Google Play. Entram também os três jogos de lógica, Vertente, Cobertura e Correnteza. A lista fica em `OTHER_GAMES`, em `scripts/game/content.gd`.
- Textos novos nos 6 idiomas; fontes chinesas, japonesa e coreana recortadas de novo. Alguns caracteres que já eram usados e saíam em branco (como 惨 e 闻) agora aparecem.

## Versão 0.9.1

- Epílogo: a caixa de lata aberta, o portão aberto e a gaiola aberta agora aparecem na arte (remendos feitos no Gemini), em qualquer ordem.
- O relógio do quarto anda de 1 em 1 minuto, para dar para acertar 3h17 (os relógios dos Caps. 1 e 5 continuam de 5 em 5).

## Versão 0.9.0

- **Epílogo — A Gaiola** jogável, com arte gerada no Gemini (Nano Banana): cocheira, quarto do coronel e poço velho, em 1924 e 1899. 11 etapas e 6 puzzles: a caixa de lata do cocheiro (3-0-0), os chapéus de 1899, a confissão de Damião Ramos, o relógio do quarto acertado na hora verdadeira, os sinais do sarilho e o relatório da perícia com três nomes. No fim, o bem-te-vi sai da gaiola. Os 4 últimos nomes de mineiros (31 de 31).
- O fim do Capítulo 5 leva ao epílogo; a tela final tem botão de créditos.
- Textos novos nos 6 idiomas; fontes chinesas, japonesa e coreana recortadas de novo com os caracteres do epílogo.
- Desenho em `docs/epilogo-a-gaiola.md`; prompts em `docs/prompts-arte-v0.9.0.md`.

## Versão 0.8.0

- **Capítulo 5 — A Mina da Aurora** jogável, já com a arte final: 13 etapas e 7 puzzles de dedução (lamparina de carbureto, escala × quadro de chapas, auditoria do paiol, relógio pela hora do último fogo, perícia da apólice, mapa verdadeiro e a lembrança no pavio). Mais 6 nomes de mineiros (27 de 31).
- Capítulo 2 com duas etapas novas: a tabela de vidros e o frasco de caneluras e losangos (tato), e a tinta de limão no alambique de 1899 com a resposta de Augusto.
- Painéis ajustados: a montagem com 6 botões quebra em 2 linhas e mostra os nomes dos passos; escolhas sobre arte cabem na tela com legenda de duas linhas.
- Textos novos nos 6 idiomas. Desenho em `docs/cap5-mina-da-aurora.md`.

## Versão 0.7.4

- Arte do Nano Banana em todo o Capítulo 4: 25 imagens (cenas, variantes, zooms e o fim) e a folha 7 de ícones, com as áreas de toque remedidas. A parede dos milagres de 1924 é tocada na própria arte, e cena e zooms mostram os ex-votos na mesma ordem.
- Os textos dos zooms (tabela, bilhete, tábua, mineiro, Livro de Batismos, Livro de Tombo) são escritos pelo jogo sobre a arte, nos 6 idiomas, com quebra de linha e girando junto com o papel inclinado.
- Prompts 118–128 em `docs/prompts-arte-v0.7.1.md` e `docs/prompts-arte-v0.7.2.md`; análises em `docs/analise-v0.7.2.md` a `docs/analise-v0.7.4.md`.

## Versão 0.7.0

- **Capítulo 4 — A Capela** jogável, com arte provisória: 13 etapas e 9 puzzles de dedução, de 9 tipos diferentes. Porta do campanário (folheto + apagador), cordas cruzadas, dobre pelos 31, mineiro de madeira de Tomás Vaz, o ex-voto que não estava lá em 1899, Livro de Batismos (Celeste é a madrinha), exame de consciência, grade do confessionário sobre o Livro de Tombo e a cruz de duas travessas que guarda a carta do coronel.
- Mais 5 nomes de mineiros (21 de 31). Sinos sintetizados (`tools/gen_audio.py cap4`). Textos nos 6 idiomas; a grade funciona em todos, porque cada tradução marca as próprias palavras.
- Ajustes da revisão de 29/11: no Cap. 1, as dicas levam ao espelho logo depois da coroa; no Cap. 3, a menina só aparece depois do baú; a passagem do aparador é a volta de Celeste e no bolso dela fica o canhoto.
- Desenho em `docs/cap4-capela.md`; prompts de arte 94 a 117 em `docs/prompts-arte-v0.7.0.md`; análise em `docs/analise-v0.7.0.md`.

## Versão 0.6.1


- Arte do Nano Banana em todo o Capítulo 3: 6 cenas, 4 variantes, 7 zooms e 5 ícones (folha 5), com as áreas de toque remedidas.
- Correções nas imagens recebidas em `tools/corrigir_cap3.py` (inicial "L" no lencinho; carretéis de 1899 em sépia).
- Imagens em WebP 65% (decidido na 0.6.1, quando a meta do APK era 35 MiB). Desde a 0.6.3 a meta é 80 MB.

## Versão 0.6.0

- **Capítulo 3 — O Quarto de Costura** jogável, com arte provisória: tesoura do cesto, molde de 1899 e o bolso secreto do vestido de luto, dechado de 1899 e a caixa de carretéis por cor, o baú com o vestidinho "L. V.", o manto dos 31 nomes com um recado em linha amarela e a menina debaixo da mesa, em 1899.
- Novo painel da caixa de carretéis; zoom do manto com as letras amarelas contornadas (legíveis sobre o linho claro).
- O fim do Capítulo 2 agora segue para o Capítulo 3. Mais 4 nomes de mineiros (16 de 31).
- Desenho do capítulo em `docs/cap3-quarto-de-costura.md`; prompts de arte em `docs/prompts-arte-v0.6.0.md`.

## Versão 0.5.5

- Os 22 ícones gerados no Nano Banana sobre fundo verde, em 4 folhas (`assets_src/folhas/`), e recortados pela cor: argolas e furos vazios, papel sólido, sem sombra nem borda branca. Para recortar de novo: `python3 tools/recortar_icone.py` (a ordem dos ícones de cada folha está no próprio script).

## Versão 0.5.4

- Ícones novos do bilhete, carta, recado e atestado; zoom do relógio da plataforma igual ao da cena.

## Versão 0.5.3

- Últimas variantes de cena (carruagem, balança equilibrada, gavetinha do pêndulo, 1899 sem a chave de corda), mostrador novo do relógio de pêndulo e parede dos relógios redesenhada.
- Medalhas do caixão do tamanho exato das aberturas; ícones sem o halo branco (`tools/limpar_icones.py`).

## Versão 0.5.2

- Texto da coroa e rótulo do frasco pintados na arte; a medalha some da coroa; medalhas do caixão iguais às do inventário.
- Parede dos relógios: zoom recortado da própria cena e hora de cada época desenhada nos dois (ponteiros pintados apagados com `tools/apagar_ponteiros.py`).
- 15 variantes de cena novas (bilheteria de 1899, espelho, cômoda, herbário, laboratório) e ícones do telegrama e do atestado.
- Imagens em WebP 78% (`tools/ajustar_importacao.py`): APK 33,3 MiB.

## Versão 0.5.1

- Arte do Nano Banana no Capítulo 2 inteiro (cenas, zooms, fim de capítulo e ícones), nas variantes de cena do prólogo e do Capítulo 1 e nos ícones novos.
- Escaninhos tocáveis direto na imagem; rótulos e livros escritos sobre o papel pintado.
- Imagens novas entram como WebP com perda (padrão do projeto); zooms limitados a 1280 px. APK 34,0 MiB.

## Versão 0.5.0

- **Prólogo mais longo** (+4 quebra-cabeças): pinça da câmara escura para tirar um telegrama do fogo de 1899, o sino da matriz que toca um sinal, o escaninho XIV com o apito e o apito nos trilhos que chama a carruagem.
- **Capítulo 1 mais longo** (+3): cartão da coroa e fechadura de flores do aparador (chavinha da gaveta dos fósforos) e a chave da porta do corredor, tirada da fechadura em 1899.
- **Capítulo 2 — A Botica** jogável, com arte provisória: receita arrancada, cadeado de letras do herbário (latim), balança de 37 gramas, os 31 atestados e o almofariz do chá do esquecimento.
- Novos painéis: grade de escolha, apito (curto/longo, também em texto), balança e almofariz; cadeados de símbolos (flores e letras).
- 12 nomes de mineiros escondidos (eram 8). Prompts de arte em `docs/prompts-arte-v0.5.0.md`; análise em `docs/analise-v0.5.0.md`.

## Versão 0.4

- 0.4.1: parede dos cinco relógios em zoom com arte própria; ponteiros e nomes desenhados por cima.

- Confirmação antes de apagar o jogo salvo; "voltar" do Android nos painéis do título volta ao título.
- APK com cerca de metade do tamanho (só arm64, texturas WebP); botões com altura mínima de toque de 48 dp.
- Nome dos mineiros escrito a giz; capa sem margem de papel.

## Versão 0.3

- 0.3.1: sem moldura nos objetos tocáveis da cena; texto da fita da coroa seguindo a curva; margens de papel cortadas das cenas para todas terem o mesmo enquadramento.

- Arte final do Capítulo 1 (salão, relógios e espelho em 1924 e 1899), zooms da coroa, do caixão e do pêndulo, carruagem e ícones de todos os itens.
- Áreas de toque refeitas sobre a arte nova; parede com cinco relógios (o quinto, "L.").

## Versão 0.2

- **Prólogo — A Estação** e **Capítulo 1 — O Velório**: 5 cenários, cada um em 1924 e em 1899, cerca de 25 quebra-cabeças. Duração estimada: 30 a 40 minutos na primeira vez.
- Câmera com chapas, **câmara escura** e entrada nas fotos de 1899; mudanças no passado alteram o presente.
- Quebra-cabeças variados: cadeados de 3 e 4 dígitos, número lido num espelho, acertar os ponteiros de um relógio, encaixar medalhas, acender velas para ter luz para fotografar.
- **Tela de item**: todo item novo aparece em tela cheia; toque duas vezes num item do inventário para examiná-lo. Documentos aparecem como papel e têm verso.
- **Nomes dos 31 mineiros** escondidos pelos cenários (8 nesta versão), registrados no caderno.
- **Som**: ambiente de 1924 e de 1899, música do menu e efeitos para cada ação.
- **Menus**: principal (continuar, novo jogo, capítulos, configurações, créditos), pausa, e configurações de volume, texto grande e "mostrar áreas de toque".
- Dicas do bem-te-vi em 3 níveis, caderno automático, salvamento a cada ação.
- Botão "voltar" do Android fecha o painel aberto ou abre a pausa, em vez de fechar o jogo.

## Como rodar no computador

1. Instale o [Godot 4.5](https://godotengine.org/download) (versão padrão, não a .NET).
2. Abra o Godot → **Importar** → escolha o arquivo `project.godot` desta pasta.
3. Aperte **F5** para jogar.

### Testes

```bash
# Regras do jogo (215 verificações)
godot --headless -s tests/run_tests.gd

# Joga o prólogo e os capítulos 1 e 2 inteiros pela interface, sem tela
godot --headless -- --smoke
```

### Gerar a versão web

Instale os *export templates* do Godot 4.5 (menu Editor → Gerenciar modelos de exportação) e rode:

```bash
godot --headless --export-release "Web" build/web/index.html
```

A versão web usa o modo sem *threads*, então funciona em qualquer hospedagem estática (GitHub Pages, itch.io).

### Gerar o APK de teste (Android)

O APK é assinado com uma **chave de teste fixa**, para que cada nova versão instale por cima da anterior sem perder o progresso. A chave não fica neste repositório.

1. Aumente `version/code` (e, se quiser, `version/name`) no preset "Android" de `export_presets.cfg`.
2. Rode:

```bash
GODOT=/caminho/godot KEYSTORE=/caminho/bentevi-teste.keystore tools/build_android.sh
```

O arquivo sai em `build/android/bentevi-<versão>-v<código>.apk`. A exportação Android exige o Java 17+ e os *export templates* do Godot 4.5.

## Onde mexer

| Quero mudar… | Arquivo |
| --- | --- |
| Textos, itens, dicas, capítulos, mineiros | `scripts/game/content.gd` |
| Posição das áreas de toque, variantes de arte, efeitos | `scripts/game/hotspots.gd` |
| Regras (o que cada objeto faz, códigos) | `scripts/game/logic.gd`, `logic_prologo.gd`, `logic_cap1.gd` |
| Menus | `scripts/ui/menus.gd` |
| Sons (gerados por síntese) | `tools/gen_audio.py` → `assets/audio/` |
| Cores, fontes e estilo dos botões | `scripts/ui/theme_factory.gd` |
| Imagens | `assets/art/` |

### Trocar ou adicionar arte

O jogo procura as imagens pelo nome e usa a arte provisória (desenhada em código) quando não encontra:

| Arquivo | Onde aparece |
| --- | --- |
| `assets/art/<vista>_<ano>.jpg` | Fundo da cena (ex.: `estacao_1924.jpg`), 1920×1080 |
| `assets/art/relogio_zoom.jpg` | Zoom do relógio |
| `assets/art/capa.jpg` | Tela de título |
| `assets/art/bemtevi.png` | Botão de dica |
| `assets/art/items/<item>.png` | Ícones do inventário e tela de item (fundo transparente) |
| `assets/art/<nome>_zoom.jpg` | Zooms: `relogio`, `coroa`, `caixao`, `pendulo` |
| `assets/art/carruagem.jpg` | Fim do prólogo |
| `assets/art/estacao_1899_sem_bilhete.jpg` etc. | Variantes depois de pegar um item (`hotspots.gd`, `ART_VARIANTS`) |

Ao trocar um cenário, confira se os retângulos em `content.gd` continuam sobre os objetos certos.

## Estrutura

```
scripts/game/    estado da partida, conteúdo e regras (sem interface)
scripts/ui/      tema, cena, inventário e painéis (cadeado, câmara escura…)
scripts/main.gd  liga a interface às regras
tests/           testes das regras
docs/            briefing e backlog
```

## Sobre a arte

As imagens atuais foram geradas com IA para prototipagem. Onde ainda não há imagem (Capítulo 1), o jogo desenha uma arte provisória em código. As músicas e a maior parte dos efeitos foram gerados com IA no ElevenLabs (`tools/importar_audio.py`); os sinos e apitos do prólogo continuam sintetizados em `tools/gen_audio.py`, porque o puzzle depende da altura do som. A fonte é a Crimson Text (SIL Open Font License, `assets/fonts/OFL.txt`). A arte do jogo é gerada por IA, sem previsão de troca por arte desenhada à mão (fica no backlog para quando houver orçamento); a Steam exige declarar conteúdo gerado por IA que o jogador vê.

Código, história e personagens © Bentevi Apps. Todos os direitos reservados.

## Idiomas

Português, inglês, chinês (simplificado e tradicional), japonês e coreano. Como traduzir textos novos: `docs/idiomas.md`.
