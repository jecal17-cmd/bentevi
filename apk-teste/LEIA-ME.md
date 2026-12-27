# APK de teste com todos os capítulos liberados

Só existe no ramo `testes/capitulos-liberados`; não levar para o `main` nem para a Google Play.

- Instala como "BENTEVI Teste" (`com.benteviapps.bentevi.teste`), ao lado do jogo normal e com progresso próprio.
- Prólogo, Capítulos 1 a 5 e Epílogo abertos no menu "Capítulos", sem loja nem tela de compra.
- Assinado com a chave de teste fixa.
- Para gerar de novo: `tools/build_android_teste.sh` (suba `version/code` no preset "Android Teste").
