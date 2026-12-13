# jaspMfrmr の導入手順

[利用案内](../README.ja.md) · [English](setup.md) · [可視化ギャラリー](../gallery/README.ja.md)

## 開発版を使う

JASP 0.99 用の `.JASPModule` ファイルを用意します。ファイルがない場合は、[公開版とその作文例](#公開版を使う)を使えます。

1. **設定 → 詳細** で **開発者モード** を有効にします。
2. **＋ → ローカルモジュールをインストール** で、お使いの環境用の `.JASPModule` を選びます。
3. 分析リボンに **MFRM & G-theory** が表示されたら、[開発版の作文例（.jasp）](../inst/examples/start/rubric-wide.jasp)を開きます。答案を表す列は `EssayID` です。

公開版と開発版の版番号はどちらも 0.1.0 です。開発版では「評定の診断」と「受験者の得点をデータに保存」を使えます。

## 公開版を使う

JASP Desktop 0.99.0 の Windows x64 版と Apple Silicon Mac 版では、[モジュールカタログ](https://ryuya-dot-com.github.io/jaspMfrmr/)から公開版 0.1.0 を導入できます。

1. JASP の **設定 → 詳細** で **開発者モード** を有効にします。
2. **モジュールライブラリの URL** に `https://ryuya-dot-com.github.io/jaspMfrmr/` を入力します。
3. 分析リボンの **＋** から **多相ラッシュ** をインストールします。
4. [公開版の作文例（.jasp）](https://raw.githubusercontent.com/Ryuya-dot-com/jaspMfrmr/v0.1.0/inst/examples/rubric-wide.jasp)を開きます。英語の結果が表示されたら、JASP の言語を日本語にして「すべて更新」を選びます。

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
destination <- path.expand("~/Library/Application Support/jaspMfrmr/JASP-0.99-0.1.0-beta")
stopifnot(system2("python3", shQuote(c("tools/prepare-jasp-macos.py", projectLibrary, destination))) == 0)
```

### JASP に開発用ライブラリを設定する

1. JASP 0.99 の **設定 → 詳細** で **開発者モード** と renv モード を有効にします。
2. **プロジェクトライブラリ** にJASP用ライブラリのディレクトリを、**モジュール名** に `jaspMfrmr` を入力します。
3. モジュールメニューの **開発者モジュールのインストール** で登録します。[同梱の分析例](../inst/examples/start/many-facet-rating-scale.jasp) を開くと、合成データ48人・768評定の列割り当て、測度・分離・閾値の表、2図を確認できます。

### 翻訳ファイルを更新する

日本語訳を編集した場合は、開発ツリーの直下で Qt Linguist の `lrelease po/QML-ja.po -qm inst/qml/translations/jaspMfrmr-ja.qm` と GNU gettext の `msgfmt --check po/R-ja.po -o inst/po/ja/LC_MESSAGES/R-jaspMfrmr.mo` を実行してから導入します。

### 保存例を検証する

テスト用パッケージを導入して jaspTools を設定し、プロジェクト直下で `Rscript tests/testthat.R` を実行します。保存例の表の期待値を生成するには `Rscript tools/generate-example-tests.R` を使います。

配布用モジュールには `renv.lock` に記録された jaspBase と jaspGraphs を組み合わせてください。導入後は `python3 tools/check-wright-map.py /path/to/JASP` でスピーキング例のコピーにライトマップを追加し、画像の保存と再読込を確認できます。
