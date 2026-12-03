# Análise: BENTEVI — versão 0.7.6

**Fonte:** código, imagem 142 e captura `50_altar` do teste de interface. **Data:** 03/12/2026. **Comparação:** `docs/analise-v0.7.5.md`.

## Resumo

Entrou a perna da botina remendada na parede da nave de 1924 (prompt 142). Com isso, o encaixe do mineiro deixa de ser injusto: as três peças certas (cabeça, braço com a picareta e perna remendada) estão à vista na cena. Nenhum problema novo.

## Comparação com a 0.7.5

| Item | Situação |
| --- | --- |
| Perna remendada ausente da parede (achado 7, sev. 3) | **Resolvido.** Na imagem 142, a IA pôs a perna no lugar do braço com o terço, e não no prego vazio. Entrou só a peça, recortada pelo contorno e pendurada à direita da bota com espora (`tools/gerar_remendos.py`, modo `peca`). O braço com o terço continua na parede, porque também é uma opção do encaixe. |
| A perna some da parede ao ser encaixada | **Sim**: `"unless": "perna_posta"` em `ART_PATCHES`. |
| Demais achados da 0.7.5 | Sem mudança (todos resolvidos, menos as duas decisões em aberto). |

## Itens próprios de puzzle game

- **Justiça:** o mineiro inteiro de 1899 mostra a picareta e a botina, e a parede de 1924 agora tem as duas peças, além de 4 distratores. A solução sai por dedução, sem tentativa e erro.
- **Observado:** a perna fica fora da área de toque da parede (`parede_milagres` termina em x 600). Não atrapalha, porque o encaixe se abre tocando no mineiro.

## Desempenho

- **APK:** 39,2 MiB (meta ≤ 80 MB).
- **Web:** cerca de 15 MiB para prólogo + 4 capítulos (meta ≤ 8 MB por capítulo).

## Em aberto

- Lista do mineiro de 1899 escrita solta na parede: passar para a legenda?
- Grade de Cardano desenhada em código: fazer em arte?
- Desbloqueio pago antes do Cap. 2.
