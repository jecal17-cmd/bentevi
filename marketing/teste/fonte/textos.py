"""Textos da campanha "Teste fechado" do BENTEVI nos 6 idiomas do jogo.

Uma chave por frase; as peças (gerar_teste.py) e o reel (reel_teste.py) só leem daqui.
Para mudar uma frase, mude aqui e rode os dois scripts de novo.
Os slogans seguem as traduções do jogo (locale/*.po, title_screen.gd) para a marca soar igual em tudo.
"""

LANGS = ["pt", "en", "ja", "ko", "zh_CN", "zh_TW"]

# Nome do idioma como aparece para quem fala o idioma (presskit e índice).
NOME = {"pt": "Português", "en": "English", "ja": "日本語", "ko": "한국어",
        "zh_CN": "简体中文", "zh_TW": "繁體中文"}

# Fonte de apoio de cada idioma: a Crimson Text cobre o latim; o resto cai na Noto Serif certa.
FONTE_CJK = {"ja": "Noto Serif JP", "ko": "Noto Serif KR", "zh_CN": "Noto Serif SC", "zh_TW": "Noto Serif TC"}

T = {
"tag": {
    "pt": "O pássaro viu tudo.", "en": "The bird saw everything.", "ja": "鳥はすべてを見ていた。",
    "ko": "새는 모든 것을 보았다.", "zh_CN": "鸟儿看见了一切。", "zh_TW": "鳥兒看見了一切。"},
"genre": {
    "pt": "Um jogo de mistério e quebra-cabeças<br>Minas Gerais, 1924",
    "en": "A mystery puzzle game<br>Minas Gerais, Brazil, 1924",
    "ja": "ミステリー謎解きゲーム<br>ブラジル・ミナスジェライス、1924年",
    "ko": "미스터리 퍼즐 게임<br>브라질 미나스제라이스, 1924년",
    "zh_CN": "悬疑解谜游戏<br>巴西米纳斯吉拉斯，1924年",
    "zh_TW": "懸疑解謎遊戲<br>巴西米納斯吉拉斯，1924年"},
"kicker": {
    "pt": "Procuram-se testadores", "en": "Testers wanted", "ja": "テスター募集",
    "ko": "테스터 모집", "zh_CN": "招募测试玩家", "zh_TW": "招募測試玩家"},
"title": {
    "pt": "Entre em 1899<br>antes de todo mundo.", "en": "Step into 1899<br>before anyone else.",
    "ja": "誰よりも先に、<br>1899年へ。", "ko": "누구보다 먼저<br>1899년으로.",
    "zh_CN": "抢先一步，<br>走进1899年。", "zh_TW": "搶先一步，<br>走進1899年。"},
"sub": {
    "pt": "Teste fechado no Android · grátis · sem anúncios",
    "en": "Android closed test · free · no ads",
    "ja": "Android クローズドテスト・無料・広告なし",
    "ko": "Android 비공개 테스트 · 무료 · 광고 없음",
    "zh_CN": "Android 封闭测试 · 免费 · 无广告",
    "zh_TW": "Android 封閉測試 · 免費 · 無廣告"},
"cta": {
    "pt": "Link na bio", "en": "Link in bio", "ja": "プロフィールのリンクから",
    "ko": "프로필 링크에서", "zh_CN": "链接见主页", "zh_TW": "連結在個人頁面"},
"cta_post": {  # peças horizontais (X, Reddit, Discord, Facebook): o link vai no texto do post
    "pt": "Inscreva-se pelo link do post", "en": "Sign up with the link in the post",
    "ja": "投稿のリンクから参加できます", "ko": "게시물의 링크로 참여하세요",
    "zh_CN": "通过帖子中的链接报名", "zh_TW": "透過貼文中的連結報名"},
"mech": {
    "pt": "Fotografe. Revele. <span class='y'>Entre.</span>",
    "en": "Photograph. Develop. <span class='y'>Step in.</span>",
    "ja": "撮る。現像する。<span class='y'>入る。</span>",
    "ko": "찍고. 현상하고. <span class='y'>들어가라.</span>",
    "zh_CN": "拍摄。冲洗。<span class='y'>走进去。</span>",
    "zh_TW": "拍攝。沖洗。<span class='y'>走進去。</span>"},
"y1924": {"pt": "1924", "en": "1924", "ja": "1924年", "ko": "1924년", "zh_CN": "1924年", "zh_TW": "1924年"},
"y1899": {
    "pt": "14 de agosto de 1899", "en": "August 14, 1899", "ja": "1899年8月14日",
    "ko": "1899년 8월 14일", "zh_CN": "1899年8月14日", "zh_TW": "1899年8月14日"},
"mech_bot": {
    "pt": "O que você muda no passado<br>muda o presente.",
    "en": "What you change in the past<br>changes the present.",
    "ja": "過去を変えれば、<br>現在が変わる。",
    "ko": "과거를 바꾸면<br>현재가 바뀐다.",
    "zh_CN": "你在过去改变的，<br>会改变现在。",
    "zh_TW": "你在過去改變的，<br>會改變現在。"},
"puz_title": {
    "pt": "Quebra-cabeças de dedução", "en": "Deduction puzzles", "ja": "推理で解く謎",
    "ko": "추리로 푸는 퍼즐", "zh_CN": "推理解谜", "zh_TW": "推理解謎"},
"puz_sub": {
    "pt": "Toda pista está na cena.<br><span class='y'>Sem chute.</span>",
    "en": "Every clue is in the scene.<br><span class='y'>No guessing.</span>",
    "ja": "手がかりはすべて画面の中に。<br><span class='y'>当てずっぽうは不要。</span>",
    "ko": "단서는 모두 화면 안에.<br><span class='y'>찍기는 필요 없다.</span>",
    "zh_CN": "线索全在画面里。<br><span class='y'>无需乱猜。</span>",
    "zh_TW": "線索全在畫面裡。<br><span class='y'>不必亂猜。</span>"},
"how_title": {
    "pt": "Como virar testador", "en": "How to become a tester", "ja": "テスターになる方法",
    "ko": "테스터가 되는 방법", "zh_CN": "如何成为测试玩家", "zh_TW": "如何成為測試玩家"},
"step1": {
    "pt": "Entre no grupo de testes<br><span class='tag'>(link na bio)</span>",
    "en": "Join the test group<br><span class='tag'>(link in bio)</span>",
    "ja": "テストグループに参加<br><span class='tag'>（プロフィールのリンク）</span>",
    "ko": "테스트 그룹 가입<br><span class='tag'>(프로필 링크)</span>",
    "zh_CN": "加入测试群组<br><span class='tag'>（链接见主页）</span>",
    "zh_TW": "加入測試群組<br><span class='tag'>（連結在個人頁面）</span>"},
"step2": {
    "pt": "Instale o BENTEVI<br>pela Google Play", "en": "Install BENTEVI<br>from Google Play",
    "ja": "Google Playで<br>BENTEVIをインストール", "ko": "Google Play에서<br>BENTEVI 설치",
    "zh_CN": "在 Google Play<br>安装 BENTEVI", "zh_TW": "在 Google Play<br>安裝 BENTEVI"},
"step3": {
    "pt": "Jogue e conte<br>o que achou", "en": "Play and tell us<br>what you think",
    "ja": "遊んで<br>感想を教えてください", "ko": "플레이하고<br>의견을 들려주세요",
    "zh_CN": "游玩并告诉我们<br>你的感受", "zh_TW": "遊玩並告訴我們<br>你的感想"},
"how_note": {
    "pt": "Fique inscrito por <span class='y'>14 dias</span>:<br>é isso que libera o jogo na loja.",
    "en": "Stay opted in for <span class='y'>14 days</span>:<br>that's what gets the game onto the store.",
    "ja": "<span class='y'>14日間</span>登録したままにしてください。<br>それがストア公開の条件です。",
    "ko": "<span class='y'>14일</span> 동안 등록을 유지해 주세요.<br>그래야 게임이 스토어에 나올 수 있어요.",
    "zh_CN": "请保持加入 <span class='y'>14天</span>：<br>这是游戏上架商店的条件。",
    "zh_TW": "請保持加入 <span class='y'>14天</span>：<br>這是遊戲上架商店的條件。"},
"langs_line": {  # mostra que o jogo fala o idioma de quem lê
    "pt": "Em português, inglês, japonês, coreano e chinês",
    "en": "In English, Portuguese, Japanese, Korean and Chinese",
    "ja": "日本語対応（英語・ポルトガル語・韓国語・中国語も）",
    "ko": "한국어 지원 (영어·포르투갈어·일본어·중국어도)",
    "zh_CN": "支持简体中文（另有繁体中文、英、葡、日、韩）",
    "zh_TW": "支援繁體中文（另有簡體中文、英、葡、日、韓）"},
}

# Legendas do reel: (início s, fim s, chave). A ordem e o tempo são iguais em todos os idiomas.
REEL = {
"r1": {"pt": "Minas Gerais, 1924.", "en": "Minas Gerais, Brazil, 1924.", "ja": "ブラジル、1924年。",
       "ko": "브라질, 1924년.", "zh_CN": "巴西，1924年。", "zh_TW": "巴西，1924年。"},
"r2": {"pt": "Um casarão fechado<br>há 25 anos.", "en": "A mansion shut<br>for 25 years.",
       "ja": "25年間、<br>閉ざされた屋敷。", "ko": "25년 동안<br>닫혀 있던 저택.",
       "zh_CN": "一座封闭了<br>25年的宅邸。", "zh_TW": "一座封閉了<br>25年的宅邸。"},
"r3": {"pt": "Toda foto que ela revela<br>mostra o mesmo dia:", "en": "Every photo she develops<br>shows the same day:",
       "ja": "彼女が現像する写真は<br>すべて同じ日を写す。", "ko": "그녀가 현상하는 사진은<br>모두 같은 날을 보여준다.",
       "zh_CN": "她冲洗出的每张照片<br>都是同一天：", "zh_TW": "她沖洗出的每張照片<br>都是同一天："},
"r4": {k: f"<span class='y'>{v}</span>" for k, v in T["y1899"].items()},
"r5": {"pt": "E ela pode <i class='y'>entrar</i> nelas.", "en": "And she can <i class='y'>step inside</i>.",
       "ja": "そして、写真の中に<span class='y'>入れる</span>。", "ko": "그리고 사진 속으로<br><span class='y'>들어갈 수 있다</span>.",
       "zh_CN": "而她，可以<span class='y'>走进</span>照片里。", "zh_TW": "而她，可以<span class='y'>走進</span>照片裡。"},
"r6": {k: v.replace("<br>", " ") for k, v in T["puz_title"].items()},
"r7": {"pt": "Sem chute. Sem anúncios.", "en": "No guessing. No ads.", "ja": "当てずっぽうなし。広告なし。",
       "ko": "찍기 없음. 광고 없음.", "zh_CN": "不靠乱猜，没有广告。", "zh_TW": "不靠亂猜，沒有廣告。"},
}
REEL_TIMES = [("r1", 0.6, 3.3), ("r2", 3.7, 6.5), ("r3", 6.9, 9.6), ("r4", 10.0, 12.5),
              ("r5", 12.8, 15.1), ("r6", 15.4, 17.9), ("r7", 18.0, 19.9)]
