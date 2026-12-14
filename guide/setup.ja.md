# jaspMfrmr の導入手順

[利用案内](../README.ja.md) · [English](setup.md) · [可視化ギャラリー](../gallery/README.ja.md)

## jaspMfrmr 0.2.0 を導入する

**Apple Silicon Mac・JASP Desktop 0.99.0** では、[Mac 用モジュール（.JASPModule）](https://github.com/Ryuya-dot-com/jaspMfrmr/releases/download/v0.2.0/jaspMfrmr_0.2.0_MacOS_arm64.JASPModule)をダウンロードします。[配布ページ](https://github.com/Ryuya-dot-com/jaspMfrmr/releases/tag/v0.2.0)から取得する場合は、**Assets** で末尾が `.JASPModule` のファイルを選びます。ソースの ZIP と SHA-256 の照合値も同じページにあります。

Windows・Linux・Intel Mac 用の 0.2.0 インストーラーはありません。[ソースからの導入手順](#ソースから導入する)は開発者向けです。Windows x64 では[旧版 0.1.0](#カタログから旧版-010-を導入する)も選べます。

### Mac での操作

1. JASP 左上の **☰ → 設定 → 詳細** を開き、**Developer mode**（開発者モード）にチェックを入れます。Mac では **⌘ キーとコンマ** を同時に押しても設定を開けます。

   <img src="../man/figures/developer-mode.png" width="176" alt="Developer mode がオンの状態">

2. 設定を閉じ、右上の青い **＋** を押します。右側の一番上にある **Install Local Module** を選び、`jaspMfrmr_0.2.0_MacOS_arm64.JASPModule` を開きます。日本語表示でも、このボタンは英語です。

   <img src="../man/figures/install-local-module.png" width="360" alt="右上の＋と、その下にある Install Local Module ボタン">

3. [作文の採点例（.jasp）](https://raw.githubusercontent.com/Ryuya-dot-com/jaspMfrmr/v0.2.0/inst/examples/start/rubric-wide.jasp)を JASP で開きます。分析リボンに **MFRM & 一般化可能性理論** が表示され、最初の表「採点票」の **採用評定数** が **44** になれば、導入と計算を確認できます。答案を識別する列は `EssayID` です。

   <img src="../man/figures/mfrmr-ribbon-ja.png" width="187" alt="作文例を開いた後の MFRM &amp; 一般化可能性理論">

### 困ったとき

- **Install Local Module が見つからない**　「設定 → 詳細」で **Developer mode** を確認します。モジュールの検索や **Module library URL** の変更は不要です。
- **リボンの文字が薄い**　データを開くと分析を選べます。英語表示でのモジュール名は **MFRM & G-theory** です。
- **旧版から更新する**　同じ手順で 0.2.0 を導入できます。旧版の分析は元のファイルを保管し、コピーを開いて「すべて更新」を選びます。使用した mfrmr が **0.4.3** であること、得点列と設定を確認してから保存します。

## カタログから旧版 0.1.0 を導入する

JASP Desktop 0.99.0 の Windows x64 版と Apple Silicon Mac 版では、[モジュールカタログ](https://ryuya-dot-com.github.io/jaspMfrmr/)から旧版 0.1.0 を導入できます。

1. JASP の **設定 → 詳細** で **Developer mode** を有効にします。
2. **Module library URL** に `https://ryuya-dot-com.github.io/jaspMfrmr/` を入力します。
3. 分析リボンの **＋** から **多相ラッシュ** をインストールします。
4. [0.1.0 の作文例（.jasp）](https://raw.githubusercontent.com/Ryuya-dot-com/jaspMfrmr/v0.1.0/inst/examples/rubric-wide.jasp)を開きます。英語の結果が表示されたら、JASP の言語を日本語にして「すべて更新」を選びます。

この例では、`Person` が受験者、`Performance` が答案を表します。

## ソースから導入する

JASP 0.99 用には R 4.5.2 を使い、プロジェクト直下で次を実行します。mfrmr は正式版 0.4.3 を、作者の R-universe からソースの SHA-256 で指定して取得します。[対応する GitHub コミット](https://github.com/Ryuya-dot-com/mfrmr/commit/7104f719592d115bc33f86a2175515802ad75ee1)・[R-universe の配布ページ](https://ryuya-dot-com.r-universe.dev/mfrmr)

```r
renv::restore()
pin <- renv::lockfile_read("renv.lock")$Packages$mfrmr
engine <- packageDescription("mfrmr")
stopifnot(identical(engine$Version, pin$Version),
          identical(engine$Repository, pin$Repository),
          identical(engine$RemoteUrl, pin$RemoteUrl),
          "mfrm_anchor_sensitivity" %in% getNamespaceExports("mfrmr"))
```

公開済みの [jaspMfrmr v0.1.0](https://github.com/Ryuya-dot-com/jaspMfrmr/releases/tag/v0.1.0) を再現する場合は、そのタグのソースZIPに同梱したアーカイブとREADMEを使います。

### Apple Silicon Mac 用の準備

macOS arm64 でJASP 0.99用ライブラリを新しく作るときは、同じRセッションで次を実行します。`destination` には新規ディレクトリを指定してください。ヘルパーは固定したパッケージをコピーし、そのコピー内のネイティブライブラリをJASP内蔵Rにリンクします。ビルドにはXcode Command Line ToolsとPython 3を使用します。

```r
projectLibrary <- renv::paths$library()
install.packages(".", repos = NULL, type = "source", lib = projectLibrary)
destination <- path.expand("~/Library/Application Support/jaspMfrmr/JASP-0.99-0.2.0")
stopifnot(system2("python3", shQuote(c("tools/prepare-jasp-macos.py", projectLibrary, destination))) == 0)
```

### JASP に開発用ライブラリを設定する

1. JASP 0.99 の **設定 → 詳細** で **Developer mode** と **Enable renv mode** を有効にします。
2. **プロジェクトライブラリ** にJASP用ライブラリのディレクトリを、**モジュール名** に `jaspMfrmr` を入力します。
3. モジュールメニューの **開発者モジュールのインストール** で登録します。[同梱の分析例](../inst/examples/start/many-facet-rating-scale.jasp) を開くと、合成データ48人・768評定の列割り当て、測度・分離・閾値の表、2図を確認できます。

### R 関数を再生成する

QML の変更後は jaspSyntax 1.4.8 が使える R 環境で、プロジェクト直下から `Rscript tools/update-wrappers.R` を実行します。確認だけなら `Rscript tools/update-wrappers.R --check` を使います。一時ディレクトリで関数を生成し、[評定尺度の R ヘルプ](../man/ratingScale.Rd)と[採点計画の R ヘルプ](../man/generalizability.Rd)の使用法に合わせて、引数の順序と既定値を維持します。新しい引数は `...` の直前に追加し、説明を記入します。想定外の既定値、画面との項目の違い、説明の欠落があれば停止します。公開関数と内部関数の両方をヘルプから参照できるようにします。

省略した引数には JASP の画面設定に応じた既定値が使われます。公開版 0.1.0 と同じく、`ratingScale()` の第4引数は `commonPlan` です。一部の開発版では第4引数が `categoryUse` でした。開発版で引数の位置だけを指定したスクリプトは、`categoryUse = TRUE` のように各項目の名前を明記してから実行してください。`version` は JASP の構文の版を指定する引数です。

### 翻訳ファイルを更新する

日本語訳を編集した場合は、開発ツリーの直下で Qt Linguist の `lrelease po/QML-ja.po -qm inst/qml/translations/jaspMfrmr-ja.qm` と GNU gettext の `msgfmt --check po/R-ja.po -o inst/po/ja/LC_MESSAGES/R-jaspMfrmr.mo` を実行してから導入します。

### 保存例を検証する

テスト用パッケージを導入して jaspTools を設定し、プロジェクト直下で `Rscript tests/testthat.R` を実行します。保存例の表の期待値を生成するには `Rscript tools/generate-example-tests.R` を使います。

配布用モジュールには `renv.lock` に記録された jaspBase と jaspGraphs を組み合わせてください。導入後は `python3 tools/check-wright-map.py /path/to/JASP` でスピーキング例のコピーにライトマップを追加し、画像の保存と再読込を確認できます。
