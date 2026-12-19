"""Textos do presskit do BENTEVI nos 6 idiomas.

Dados que ainda dependem de decisão ficam em CONFIG, num lugar só:
troque e rode gerar_presskit.py de novo.
"""

CONFIG = {
    "email": "{EMAIL}",                     # e-mail de imprensa (ainda não definido)
    "web": "https://jecal17-cmd.github.io/bentevi/",
    "teste": "https://play.google.com/apps/testing/com.benteviapps.bentevi",
    "grupo": "https://groups.google.com/g/testadores-bentevi",  # Grupo do Google do teste fechado
    "instagram": "",                        # @ do perfil, se quiser mostrar
}

# Rótulos da ficha técnica e títulos de seção
UI = {
"play_group": {"pt": "Grupo de testadores", "en": "Testers group", "ja": "テスターグループ", "ko": "테스터 그룹", "zh_CN": "测试者群组", "zh_TW": "測試者群組"},
"factsheet": {"pt": "Ficha técnica", "en": "Factsheet", "ja": "基本情報", "ko": "기본 정보", "zh_CN": "基本信息", "zh_TW": "基本資訊"},
"developer": {"pt": "Desenvolvedora", "en": "Developer", "ja": "開発", "ko": "개발사", "zh_CN": "开发商", "zh_TW": "開發商"},
"based": {"pt": "Brasil", "en": "Brazil", "ja": "ブラジル", "ko": "브라질", "zh_CN": "巴西", "zh_TW": "巴西"},
"release": {"pt": "Lançamento", "en": "Release", "ja": "リリース", "ko": "출시", "zh_CN": "发售", "zh_TW": "發售"},
"release_v": {
    "pt": "Android: teste fechado em andamento; lançamento em 2027.<br>PC (Steam): planejado.",
    "en": "Android: closed test under way; launch in 2027.<br>PC (Steam): planned.",
    "ja": "Android：クローズドテスト実施中、2027年リリース予定<br>PC（Steam）：予定",
    "ko": "Android: 비공개 테스트 진행 중, 2027년 출시 예정<br>PC(Steam): 예정",
    "zh_CN": "Android：封闭测试进行中，2027年上线<br>PC（Steam）：计划中",
    "zh_TW": "Android：封閉測試進行中，2027年上線<br>PC（Steam）：規劃中"},
"platforms": {"pt": "Plataformas", "en": "Platforms", "ja": "プラットフォーム", "ko": "플랫폼", "zh_CN": "平台", "zh_TW": "平台"},
"platforms_v": {
    "pt": "Android · navegador (demo) · PC (planejado)", "en": "Android · browser (demo) · PC (planned)",
    "ja": "Android・ブラウザ（体験版）・PC（予定）", "ko": "Android · 브라우저(체험판) · PC(예정)",
    "zh_CN": "Android · 网页（试玩版）· PC（计划中）", "zh_TW": "Android · 網頁（試玩版）· PC（規劃中）"},
"price": {"pt": "Preço", "en": "Price", "ja": "価格", "ko": "가격", "zh_CN": "价格", "zh_TW": "價格"},
"price_v": {
    "pt": "Grátis para começar (prólogo e Capítulo 1). Jogo completo por compra única. Sem anúncios, sem assinatura.",
    "en": "Free to start (prologue and Chapter 1). Full game via a one-time purchase. No ads, no subscription.",
    "ja": "序章と第1章は無料。本編は買い切り。広告・サブスクなし。",
    "ko": "프롤로그와 1장 무료. 전체 게임은 1회 구매. 광고·구독 없음.",
    "zh_CN": "序章和第一章免费，完整版一次性购买。无广告、无订阅。",
    "zh_TW": "序章和第一章免費，完整版一次性購買。無廣告、無訂閱。"},
"genre": {"pt": "Gênero", "en": "Genre", "ja": "ジャンル", "ko": "장르", "zh_CN": "类型", "zh_TW": "類型"},
"genre_v": {
    "pt": "Mistério · quebra-cabeças · escape room (point-and-click)", "en": "Mystery · puzzle · escape room (point-and-click)",
    "ja": "ミステリー・謎解き・脱出ゲーム（ポイント＆クリック）", "ko": "미스터리 · 퍼즐 · 방탈출(포인트 앤 클릭)",
    "zh_CN": "悬疑 · 解谜 · 密室逃脱（点击冒险）", "zh_TW": "懸疑 · 解謎 · 密室逃脫（點擊冒險）"},
"length": {"pt": "Duração", "en": "Length", "ja": "プレイ時間", "ko": "플레이 시간", "zh_CN": "游戏时长", "zh_TW": "遊戲時長"},
"length_v": {"pt": "3 a 4 horas", "en": "3 to 4 hours", "ja": "約3〜4時間", "ko": "약 3~4시간", "zh_CN": "约3至4小时", "zh_TW": "約3至4小時"},
"languages": {"pt": "Idiomas", "en": "Languages", "ja": "対応言語", "ko": "지원 언어", "zh_CN": "支持语言", "zh_TW": "支援語言"},
"languages_v": {
    "pt": "Português, inglês, japonês, coreano, chinês simplificado e tradicional",
    "en": "English, Portuguese, Japanese, Korean, Simplified and Traditional Chinese",
    "ja": "日本語、英語、ポルトガル語、韓国語、中国語（簡体字・繁体字）",
    "ko": "한국어, 영어, 포르투갈어, 일본어, 중국어(간체·번체)",
    "zh_CN": "简体中文、繁体中文、英语、葡萄牙语、日语、韩语",
    "zh_TW": "繁體中文、簡體中文、英語、葡萄牙語、日語、韓語"},
"engine": {"pt": "Motor", "en": "Engine", "ja": "エンジン", "ko": "엔진", "zh_CN": "引擎", "zh_TW": "引擎"},
"play": {"pt": "Jogue agora", "en": "Play now", "ja": "今すぐ遊ぶ", "ko": "지금 플레이", "zh_CN": "立即试玩", "zh_TW": "立即試玩"},
"play_web": {"pt": "Demo no navegador", "en": "Browser demo", "ja": "ブラウザ体験版", "ko": "브라우저 체험판", "zh_CN": "网页试玩版", "zh_TW": "網頁試玩版"},
"play_test": {"pt": "Teste fechado no Android", "en": "Android closed test", "ja": "Androidクローズドテスト", "ko": "Android 비공개 테스트", "zh_CN": "Android 封闭测试", "zh_TW": "Android 封閉測試"},
"contact": {"pt": "Contato de imprensa", "en": "Press contact", "ja": "プレスお問い合わせ", "ko": "보도 문의", "zh_CN": "媒体联系", "zh_TW": "媒體聯絡"},
"description": {"pt": "Sobre o jogo", "en": "About the game", "ja": "ゲーム紹介", "ko": "게임 소개", "zh_CN": "游戏简介", "zh_TW": "遊戲簡介"},
"features": {"pt": "Destaques", "en": "Features", "ja": "特徴", "ko": "특징", "zh_CN": "游戏特色", "zh_TW": "遊戲特色"},
"videos": {"pt": "Vídeos", "en": "Videos", "ja": "動画", "ko": "영상", "zh_CN": "视频", "zh_TW": "影片"},
"screens": {"pt": "Capturas de tela", "en": "Screenshots", "ja": "スクリーンショット", "ko": "스크린샷", "zh_CN": "游戏截图", "zh_TW": "遊戲截圖"},
"logos": {"pt": "Logo, ícone e arte", "en": "Logo, icon and art", "ja": "ロゴ・アイコン・アート", "ko": "로고·아이콘·아트", "zh_CN": "标志、图标与美术", "zh_TW": "標誌、圖示與美術"},
"about": {"pt": "Sobre a Bentevi Apps", "en": "About Bentevi Apps", "ja": "Bentevi Appsについて", "ko": "Bentevi Apps 소개", "zh_CN": "关于 Bentevi Apps", "zh_TW": "關於 Bentevi Apps"},
"download": {"pt": "Baixar tudo (.zip)", "en": "Download everything (.zip)", "ja": "一括ダウンロード（.zip）", "ko": "전체 다운로드(.zip)", "zh_CN": "全部下载（.zip）", "zh_TW": "全部下載（.zip）"},
"release_pr": {"pt": "Release para a imprensa", "en": "Press release", "ja": "プレスリリース", "ko": "보도자료", "zh_CN": "新闻稿", "zh_TW": "新聞稿"},
"credits": {"pt": "Créditos", "en": "Credits", "ja": "クレジット", "ko": "크레딧", "zh_CN": "制作人员", "zh_TW": "製作人員"},
"credits_v": {
    "pt": "Jogo, roteiro e programação: Bentevi Apps. Arte gerada com inteligência artificial (Nano Banana) e retocada pela equipe. Música e efeitos: ElevenLabs. Fontes: Crimson Text e Noto Serif CJK (SIL OFL).",
    "en": "Game, writing and code: Bentevi Apps. Art generated with artificial intelligence (Nano Banana) and retouched by the team. Music and sound effects: ElevenLabs. Fonts: Crimson Text and Noto Serif CJK (SIL OFL).",
    "ja": "ゲーム・シナリオ・プログラム：Bentevi Apps。アートはAI（Nano Banana）で生成し、チームが加筆。音楽・効果音：ElevenLabs。フォント：Crimson Text、Noto Serif CJK（SIL OFL）。",
    "ko": "게임·시나리오·프로그래밍: Bentevi Apps. 아트는 AI(Nano Banana)로 생성 후 팀이 보정. 음악·효과음: ElevenLabs. 폰트: Crimson Text, Noto Serif CJK(SIL OFL).",
    "zh_CN": "游戏、剧本与程序：Bentevi Apps。美术由人工智能（Nano Banana）生成并经团队修饰。音乐与音效：ElevenLabs。字体：Crimson Text、Noto Serif CJK（SIL OFL）。",
    "zh_TW": "遊戲、劇本與程式：Bentevi Apps。美術由人工智慧（Nano Banana）生成並經團隊修飾。音樂與音效：ElevenLabs。字型：Crimson Text、Noto Serif CJK（SIL OFL）。"},
"use": {
    "pt": "Todo o material desta página pode ser usado em matérias, vídeos e transmissões sobre o jogo.",
    "en": "Everything on this page may be used in articles, videos and streams about the game.",
    "ja": "このページの素材は、本作に関する記事・動画・配信で自由にご利用いただけます。",
    "ko": "이 페이지의 모든 자료는 게임에 관한 기사, 영상, 방송에 자유롭게 사용할 수 있습니다.",
    "zh_CN": "本页所有素材均可用于介绍本作的文章、视频和直播。",
    "zh_TW": "本頁所有素材均可用於介紹本作的文章、影片和直播。"},
"teaser_pt": {"pt": "Teaser \"Em breve\" (narrado em português)", "en": "\"Coming soon\" teaser (Portuguese narration)",
    "ja": "「近日公開」ティーザー（ポルトガル語ナレーション）", "ko": "'곧 출시' 티저(포르투갈어 내레이션)",
    "zh_CN": "「即将推出」预告（葡萄牙语旁白）", "zh_TW": "「即將推出」預告（葡萄牙語旁白）"},
"trailer_test": {"pt": "Vídeo do teste (16:9 e 9:16)", "en": "Test call video (16:9 and 9:16)",
    "ja": "テスター募集動画（16:9・9:16）", "ko": "테스터 모집 영상(16:9·9:16)",
    "zh_CN": "测试招募视频（16:9 与 9:16）", "zh_TW": "測試招募影片（16:9 與 9:16）"},
}

PITCH = {
"pt": "Fotografe, revele e entre na foto: um mistério de 1899 no interior de Minas Gerais.",
"en": "Photograph, develop and step into the photo: an 1899 mystery in the hills of Minas Gerais, Brazil.",
"ja": "撮影し、現像し、写真の中へ。ブラジル・ミナスジェライスの1899年をめぐるミステリー。",
"ko": "찍고, 현상하고, 사진 속으로. 브라질 미나스제라이스의 1899년을 둘러싼 미스터리.",
"zh_CN": "拍摄、冲洗、走进照片：发生在巴西米纳斯吉拉斯1899年的悬疑故事。",
"zh_TW": "拍攝、沖洗、走進照片：發生在巴西米納斯吉拉斯1899年的懸疑故事。",
}

DESC = {
"pt": ["Minas Gerais, 1924. Lúcia Vaz, perita de seguros, desce numa estação vazia para investigar um casarão fechado há 25 anos. Toda foto que ela revela mostra o lugar como ele era em 14 de agosto de 1899, o dia em que 31 mineiros morreram na Mina da Aurora. E ela pode entrar nelas.",
       "BENTEVI é um jogo de mistério e quebra-cabeças em estilo escape room, em sépia, com um único amarelo: o peito do bem-te-vi que não para de olhar para você. O que Lúcia encontra e muda em 1899 volta com ela para 1924, mas o passado resiste."],
"en": ["Minas Gerais, Brazil, 1924. Lúcia Vaz, an insurance investigator, steps off at an empty station to look into a mansion that has been shut for 25 years. Every photo she develops shows the place as it was on August 14, 1899, the day 31 miners died in the Aurora Mine. And she can step inside them.",
       "BENTEVI is an escape-room style mystery puzzle game in sepia, with a single touch of yellow: the breast of the great kiskadee (bem-te-vi) that never stops watching you. What Lúcia finds and changes in 1899 comes back with her to 1924, but the past pushes back."],
"ja": ["1924年、ブラジル・ミナスジェライス。保険調査員のLúcia Vazは、25年間閉ざされた屋敷を調べるため、無人の駅に降り立つ。彼女が現像する写真には、どれも1899年8月14日、アウロラ鉱山で31人の鉱夫が命を落とした日の姿が写っている。そして彼女は、その写真の中に入ることができる。",
       "『BENTEVI』は、セピアの世界にただ一色の黄色、こちらを見つめ続けるキバラオオタイランチョウ（ベンテビ）の胸元だけが光る、脱出ゲーム風のミステリー謎解きゲーム。1899年で見つけたもの、変えたことは1924年へと持ち帰られる。しかし過去は、簡単には変わらない。"],
"ko": ["1924년, 브라질 미나스제라이스. 보험 조사관 Lúcia Vaz는 25년 동안 닫혀 있던 저택을 조사하러 텅 빈 기차역에 내린다. 그녀가 현상하는 사진은 모두 1899년 8월 14일, 아우로라 광산에서 광부 31명이 목숨을 잃은 그날의 모습을 보여준다. 그리고 그녀는 그 사진 속으로 들어갈 수 있다.",
       "BENTEVI는 세피아 톤 속에 단 하나의 노란색, 당신을 계속 바라보는 큰키스카디(벤테비)의 가슴만이 빛나는 방탈출 스타일 미스터리 퍼즐 게임입니다. Lúcia가 1899년에서 찾고 바꾼 것은 1924년으로 돌아오지만, 과거는 쉽게 바뀌지 않습니다."],
"zh_CN": ["1924年，巴西米纳斯吉拉斯。保险调查员Lúcia Vaz在一座空无一人的车站下车，前来调查一栋封闭了25年的宅邸。她冲洗出的每张照片，都是1899年8月14日的景象——那一天，31名矿工在曙光矿中丧生。而她，可以走进照片里。",
          "《BENTEVI》是一款密室逃脱风格的悬疑解谜游戏，整个世界只有棕褐色，唯一的一抹黄，是一直注视着你的大食蝇霸鹟（bem-te-vi）的胸羽。Lúcia 在1899年找到和改变的一切，都会随她回到1924年，但过去并不会轻易让步。"],
"zh_TW": ["1924年，巴西米納斯吉拉斯。保險調查員Lúcia Vaz在一座空無一人的車站下車，前來調查一棟封閉了25年的宅邸。她沖洗出的每張照片，都是1899年8月14日的景象——那一天，31名礦工在曙光礦中喪生。而她，可以走進照片裡。",
          "《BENTEVI》是一款密室逃脫風格的懸疑解謎遊戲，整個世界只有棕褐色，唯一的一抹黃，是一直注視著你的大食蠅霸鶲（bem-te-vi）的胸羽。Lúcia 在1899年找到和改變的一切，都會隨她回到1924年，但過去並不會輕易讓步。"],
}

FEATURES = {
"pt": ["<b>Fotografe, revele, entre.</b> Câmera de fole, chapas de vidro contadas e câmara escura: cada foto é uma porta para 1899.",
       "<b>Dedução, não chute.</b> Toda pista está na cena ou no caderno de Lúcia.",
       "<b>Prólogo, cinco capítulos e epílogo</b>, com dezenas de quebra-cabeças de tipos diferentes.",
       "<b>31 nomes.</b> Encontre os mineiros esquecidos e libere o final secreto.",
       "<b>Dicas do bem-te-vi em três níveis</b>, texto grande e contorno das áreas de toque.",
       "<b>Sem anúncios e sem internet obrigatória.</b>"],
"en": ["<b>Photograph, develop, step in.</b> A bellows camera, a limited stock of glass plates and a darkroom: every photo is a door to 1899.",
       "<b>Deduction, not guessing.</b> Every clue is in the scene or in Lúcia's notebook.",
       "<b>A prologue, five chapters and an epilogue</b>, with dozens of puzzles of many kinds.",
       "<b>31 names.</b> Find the forgotten miners and unlock the secret ending.",
       "<b>Three-level hints from the bem-te-vi</b>, large text and touch-area outlines.",
       "<b>No ads, no internet required.</b>"],
"ja": ["<b>撮る、現像する、入る。</b>蛇腹カメラ、数に限りのあるガラス乾板、そして暗室。すべての写真が1899年への扉になる。",
       "<b>当てずっぽうではなく推理で。</b>手がかりはすべて画面の中か、Lúcia の手帳にある。",
       "<b>序章・全5章・終章</b>。種類の異なる数十の謎。",
       "<b>31の名前。</b>忘れられた鉱夫たちの名を集め、隠しエンディングへ。",
       "<b>ベンテビによる3段階のヒント</b>、大きな文字、タッチ範囲の表示。",
       "<b>広告なし、オフラインで遊べる。</b>"],
"ko": ["<b>찍고, 현상하고, 들어가라.</b> 주름상자 카메라, 수가 정해진 유리 건판, 그리고 암실. 모든 사진이 1899년으로 가는 문이 된다.",
       "<b>찍기가 아닌 추리.</b> 모든 단서는 화면 속이나 Lúcia의 수첩에 있다.",
       "<b>프롤로그, 5개의 장, 에필로그</b>, 다양한 종류의 퍼즐 수십 개.",
       "<b>31개의 이름.</b> 잊힌 광부들을 찾아 숨겨진 엔딩을 연다.",
       "<b>벤테비의 3단계 힌트</b>, 큰 글씨, 터치 영역 표시.",
       "<b>광고 없음, 인터넷 연결 불필요.</b>"],
"zh_CN": ["<b>拍摄、冲洗、走进去。</b>风箱相机、数量有限的玻璃底片和暗房：每张照片都是通往1899年的门。",
          "<b>靠推理，不靠乱猜。</b>所有线索都在画面中或Lúcia 的笔记本里。",
          "<b>序章、五个章节和终章</b>，数十个类型各异的谜题。",
          "<b>31个名字。</b>找回被遗忘的矿工，解锁隐藏结局。",
          "<b>bem-te-vi 三级提示</b>、大字体与点击区域轮廓。",
          "<b>无广告，无需联网。</b>"],
"zh_TW": ["<b>拍攝、沖洗、走進去。</b>風箱相機、數量有限的玻璃底片和暗房：每張照片都是通往1899年的門。",
          "<b>靠推理，不靠亂猜。</b>所有線索都在畫面中或Lúcia 的筆記本裡。",
          "<b>序章、五個章節和終章</b>，數十個類型各異的謎題。",
          "<b>31個名字。</b>找回被遺忘的礦工，解鎖隱藏結局。",
          "<b>bem-te-vi 三級提示</b>、大字體與點擊區域輪廓。",
          "<b>無廣告，無需連網。</b>"],
}

ABOUT = {
"pt": "A Bentevi Apps é um estúdio independente brasileiro. BENTEVI é o primeiro jogo do estúdio, inspirado nos escape rooms de atmosfera surreal e na história das minas de Minas Gerais.",
"en": "Bentevi Apps is an independent studio from Brazil. BENTEVI is its first game, inspired by atmospheric escape-room games and by the mining history of Minas Gerais.",
"ja": "Bentevi Appsはブラジルのインディースタジオです。『BENTEVI』はスタジオ初の作品で、雰囲気のある脱出ゲームと、ミナスジェライスの鉱山の歴史から着想を得ています。",
"ko": "Bentevi Apps는 브라질의 인디 스튜디오입니다. BENTEVI는 스튜디오의 첫 작품으로, 분위기 있는 방탈출 게임과 미나스제라이스 광산의 역사에서 영감을 받았습니다.",
"zh_CN": "Bentevi Apps 是一家来自巴西的独立工作室。《BENTEVI》是工作室的首款作品，灵感来自氛围感十足的密室逃脱游戏，以及米纳斯吉拉斯的矿业历史。",
"zh_TW": "Bentevi Apps 是一家來自巴西的獨立工作室。《BENTEVI》是工作室的首款作品，靈感來自氛圍感十足的密室逃脫遊戲，以及米納斯吉拉斯的礦業歷史。",
}

# Release curto para mandar por e-mail (o corpo vai também em release-<idioma>.txt no pacote)
PRESS = {
"pt": ("BENTEVI, mistério brasileiro em que você entra nas fotografias, abre teste fechado no Android",
       "A Bentevi Apps abriu o teste fechado de BENTEVI, jogo de mistério e quebra-cabeças em estilo escape room ambientado em Minas Gerais, em 1924. A perita de seguros Lúcia Vaz revela fotografias que sempre mostram o mesmo dia, 14 de agosto de 1899, quando 31 mineiros morreram na Mina da Aurora, e pode entrar nelas para mudar o passado.\n\nO jogo tem prólogo, cinco capítulos e epílogo, quebra-cabeças de dedução, dicas em três níveis e textos em seis idiomas. O prólogo e o Capítulo 1 são gratuitos; o jogo completo é liberado por compra única, sem anúncios. O lançamento na Google Play está previsto para 2027, com versão para PC planejada."),
"en": ("BENTEVI, a Brazilian mystery where you step into photographs, opens its Android closed test",
       "Bentevi Apps has opened the closed test of BENTEVI, an escape-room style mystery puzzle game set in Minas Gerais, Brazil, in 1924. Insurance investigator Lúcia Vaz develops photographs that always show the same day, August 14, 1899, when 31 miners died in the Aurora Mine, and she can step into them to change the past.\n\nThe game features a prologue, five chapters and an epilogue, deduction puzzles, three-level hints and text in six languages. The prologue and Chapter 1 are free; the full game is unlocked with a one-time purchase, with no ads. The Google Play launch is planned for 2027, with a PC version planned."),
"ja": ("写真の中に入るブラジル発ミステリー『BENTEVI』、Androidでクローズドテストを開始",
       "Bentevi Appsは、1924年のブラジル・ミナスジェライスを舞台にした脱出ゲーム風ミステリー謎解きゲーム『BENTEVI』のクローズドテストを開始しました。保険調査員Lúcia Vazが現像する写真には、31人の鉱夫がアウロラ鉱山で命を落とした1899年8月14日が必ず写っており、彼女はその中に入って過去を変えることができます。\n\n序章・全5章・終章、推理型の謎解き、3段階のヒント、6言語のテキストを収録。序章と第1章は無料、本編は買い切りで広告はありません。Google Playでのリリースは2027年を予定し、PC版も計画中です。"),
"ko": ("사진 속으로 들어가는 브라질 미스터리 BENTEVI, Android 비공개 테스트 시작",
       "Bentevi Apps가 1924년 브라질 미나스제라이스를 배경으로 한 방탈출 스타일 미스터리 퍼즐 게임 BENTEVI의 비공개 테스트를 시작했습니다. 보험 조사관 Lúcia Vaz가 현상하는 사진은 언제나 광부 31명이 아우로라 광산에서 숨진 1899년 8월 14일을 보여주며, 그녀는 그 안으로 들어가 과거를 바꿀 수 있습니다.\n\n게임은 프롤로그, 5개의 장, 에필로그와 추리형 퍼즐, 3단계 힌트, 6개 언어 텍스트를 담고 있습니다. 프롤로그와 1장은 무료이며 전체 게임은 광고 없는 1회 구매로 열립니다. Google Play 출시는 2027년 예정이며 PC 버전도 계획 중입니다."),
"zh_CN": ("可以走进照片的巴西悬疑游戏《BENTEVI》开启 Android 封闭测试",
          "Bentevi Apps 宣布开启《BENTEVI》的封闭测试。这是一款以1924年巴西米纳斯吉拉斯为背景的密室逃脱风格悬疑解谜游戏。保险调查员Lúcia Vaz冲洗出的照片，总是显示1899年8月14日——31名矿工在曙光矿遇难的那一天，而她可以走进照片，改变过去。\n\n游戏包含序章、五个章节和终章，推理型谜题、三级提示，以及六种语言文本。序章和第一章免费，完整版一次性购买解锁，无广告。Google Play 版预计2027年上线，PC 版也在计划中。"),
"zh_TW": ("可以走進照片的巴西懸疑遊戲《BENTEVI》開啟 Android 封閉測試",
          "Bentevi Apps 宣布開啟《BENTEVI》的封閉測試。這是一款以1924年巴西米納斯吉拉斯為背景的密室逃脫風格懸疑解謎遊戲。保險調查員Lúcia Vaz沖洗出的照片，總是顯示1899年8月14日——31名礦工在曙光礦罹難的那一天，而她可以走進照片，改變過去。\n\n遊戲包含序章、五個章節和終章，推理型謎題、三級提示，以及六種語言文本。序章和第一章免費，完整版一次性購買解鎖，無廣告。Google Play 版預計2027年上線，PC 版也在規劃中。"),
}

# Capturas escolhidas (nomes do teste de interface). Ficam de fora as que contam o enredo
# (caderno com a menina, carta, finais) e as que entregam a resposta de um enigma.
CAPTURAS = ["00_menu", "02_bilheteria_1924", "06b_telegrama", "09_camara_escura",
            "13_salao_aceso", "23_balanca", "53_viga_cordas", "70_bocamina"]
