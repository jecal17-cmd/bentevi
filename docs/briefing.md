# Briefing do protótipo

**Jogo:** BENTEVI — O pássaro viu tudo. Point-and-click de suspense em estilo *escape room*.

**Ação principal:** explorar uma cena, fotografar, revelar a chapa e entrar no passado para mudar o presente.

**Público:** adultos de 18 a 40 anos, fãs de mistério e de jogos como os da Rusty Lake; jogam no celular e no PC.

**Conta e dados:** sem login. Salvamento local automático (`user://bentevi_save.json`). Funciona offline.

**Monetização (jogo final):** compra única na Steam; no celular, prólogo e capítulo 1 grátis com desbloqueio do jogo completo. Sem anúncios.
No Android, o desbloqueio é uma compra única na Google Play: produto `jogo_completo` (não consumível), US$ 4,99 / R$ 19,99, oferecido ao seguir do Capítulo 1 para o 2, ao escolher um capítulo travado e ao continuar um save que já passou do Capítulo 1. A compra fica guardada à parte do save (`user://bentevi_compra.cfg`), tem botão de restaurar e some se for reembolsada. Na web, e em builds com a feature `demo`, o jogo para no fim do Capítulo 1. No PC o jogo vem completo. Código: `scripts/game/store.gd`.

**Marca:** Bentevi Apps. Paleta sépia com um único acento amarelo (`#f2c230`), o peito do bem-te-vi.

**Tecnologia:** Godot 4.5, GDScript, renderizador Compatibility (roda em celulares simples e no navegador).

## MVP deste protótipo

Prólogo completo (A Estação): duas vistas, 4 itens, cadeado, câmera, câmara escura, entrada em 1899, dicas em 3 níveis, caderno, salvamento e final.

**Critério de sucesso:** 4 de 5 testadores dizem, sem ajuda, que entrar na foto foi o momento mais marcante.
