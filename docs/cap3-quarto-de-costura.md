# Capítulo 3 — O Quarto de Costura (desenho, v0.6.0)

Plano aprovado: "Bordado como cifra; carretéis por cor; manequim com bolsos ocultos. Celeste escondeu a menina sob a mesa e a mandou para o Rio. A menina é Lúcia." Duração-alvo: 35 min.

## Vistas (anel de setas)

| Vista | 1924 | 1899 |
|---|---|---|
| **Mesa da máquina** (`costura`, início) | Máquina de costura de pedal parada, linha amarela na agulha; mesa de corte com toalha até o chão; cesto com a tesoura; caixa de carretéis com 5 encaixes entalhados | Máquina correndo sozinha; caixa aberta com linhas novas; embaixo da toalha, alguém prende a respiração |
| **Manequim** (`manequim`) | Vestido de luto de Celeste no manequim, bolsos costurados à mão; marca de um papel na parede; gaveteiro de aviamentos | No manequim, um vestidinho de viagem de criança, alinhavado; o molde pregado na parede |
| **Manto dos nomes** (`bastidor`) | Bastidor de pé com o manto dos 31 nomes; cadeira de Celeste; baú trancado; dechado na parede, sem etiquetas | Bastidor pequeno com um lencinho começado; o dechado novo, com etiquetas de cada linha |

## Cadeia de quebra-cabeças (8 etapas, 2 ramos em paralelo)

```
cesto → tesoura ─┐
molde (1899) ────┴→ bolso secreto do manequim → carretel amarelo + passagem
dechado (1899) + tampa da caixa + carretel amarelo → carretéis na ordem → chave do baú → baú → vestidinho "L. V."
manto (1924): letras em amarelo = SOB A MESA ──→ debaixo da mesa, em 1899: a menina
Fim: baú aberto + a menina vista
```

| # | Etapa | Pista (onde) | Solução |
|---|---|---|---|
| 1 | Tesoura | Cesto de costura (mesa, 1924) | Pegar |
| 2 | Molde | Molde na parede (manequim, 1899): "Como em todos os meus vestidos: bolso secreto do lado do coração de quem veste." | Ler |
| 3 | Bolso secreto | Molde + o manequim está de frente para Lúcia | Tesoura no vestido → **Peito, à direita** (o coração de quem veste fica à direita de quem olha). Dá o carretel amarelo e a passagem |
| 4 | Dechado | Dechado (bastidor, 1899): motivo → linha. Pássaro = amarelo, Lua = marfim, Flor = carmim, Folha = musgo, Estrela = anil (Cruz = preto e Coração = vinho são distratores) | Ler |
| 5 | Carretéis por cor | Tampa da caixa (mesa, 1924): lua, flor, pássaro, folha, estrela | **Marfim, Carmim, Amarelo, Musgo, Anil** → chave do baú |
| 6 | Baú | Chave do baú | Abrir → vestidinho de viagem, barra alinhavada, "L. V." bordado em amarelo na gola |
| 7 | Manto (cifra) | Manto (bastidor, 1924): 31 primeiros nomes; uma letra por nome em linha amarela, na ordem | **SOB A MESA** |
| 8 | A menina | Debaixo da mesa, em 1899 (só depois de ler o manto) | Ver a menina; "Estender a mão" → o passado resiste |

As cores das linhas vêm escritas nas etiquetas e no dechado: o puzzle não depende de enxergar cor, o que respeita a paleta sépia e a acessibilidade.

## Nomes de mineiros (+4 → 16 de 31)

| Índice | Mineiro | Onde |
|---|---|---|
| 11 | Geraldo Souza | A lápis na borda do molde (manequim, 1899) |
| 12 | Cícero Antunes | Gravado na base de ferro da máquina (mesa, 1924) |
| 13 | Domingos Ferreira | Bordado sob o assento da cadeira de Celeste (bastidor, 1924) |
| 15 | Vicente Paulo | Riscado na roda de ferro do pedal (mesa, 1899) |

## Detalhes de enredo novos (precisam de aprovação)

- O bolso secreto do vestido de luto guarda a **passagem** São Lázaro → Rio, 15/08/1899, trem das 5h10, "uma criança", e no verso: "Rua do Catete, 112. Que não volte nunca." Celeste a carrega junto ao coração há 25 anos (contraste com a carta de 1924: "Volte para casa").
- O **vestidinho de viagem** que Celeste costurava em 1899 para a menina ficou no baú: não deu tempo de terminar.
- A **máquina de costura** correu para abafar o choro da menina enquanto Augusto a procurava ("Onde está a filha do Vaz?"). Celeste não respondeu — e nunca mais falou.
- Coerência com o prólogo: o bilhete de 14/08 (Rio → São Lázaro, acompanhante "C. Monteverde") vira a ida; a passagem de 15/08 é a volta.

## Dicas e caderno

8 etapas × 3 níveis em `content.gd` (`c3_tesoura` … `c3_menina`). Toda pista lida vai para o caderno.
