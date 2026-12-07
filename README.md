# jaspMfrmr

JASP の **Many-Facet Rasch → Many-Facet Rating Scale Model** で、多相ラッシュ評定尺度モデルを実行できます。1行を1件の評定とする縦長データを使います。

| 入力 | 割り当てる列 |
| --- | --- |
| Person ID | 採点される受験者・対象者の識別子 |
| Facets | 評価者、観点などの識別子を1列以上 |
| Rating | 整数の評点。順序尺度の列は数値のカテゴリラベルを用いる |

各ファセットに共通の閾値を置き、MMLで較正します。評定尺度の両端は観測値から取得します。採点規準の最低点・最高点が観測されていない場合は **Specify possible rating range** で指定できます。

結果には推定に使用した評定数、連結成分数、全評定が最低点または最高点だった人数、収束・推論の状態が表示されます。推論可能な場合は受験者のEAPと事後標準偏差、ファセット測度とモデル標準誤差、共通閾値が表示されます。Wright map と Category probability curves は同じ推定結果から追加できます。

## JASPで開く

1. JASP 0.99 の **Preferences → Advanced** で **Developer mode** と **Enable renv mode** を有効にします。
2. **Project library** にJASP用ライブラリのディレクトリを、**Module name** に `jaspMfrmr` を入力します。
3. モジュールメニューの **Install Developer Module** で読み込みます。[同梱の分析例](inst/examples/many-facet-rating-scale.jasp) を開くと、合成データ48人・768評定の列割り当て、4表、2図を確認できます。

## ローカル開発で使う mfrmr

このモジュールは mfrmr 0.4.1 のレビュー済みソースを使います。基準コミットは
`01ad0f0e84a360be6db574ac901d674ce3e6ecc2`（ローカルタグ
`jasp-baseline/0.4.1-review-fixes`）です。ソースアーカイブを
`renv/cellar/mfrmr/mfrmr_0.4.1.tar.gz` に同梱しています。

プロジェクト直下で次のコマンドを実行すると、アーカイブの内容を照合できます。

```sh
printf '%s  %s\n' 09597fb2bad86fed2fc18a9c2886c8cb2e306d48f029fd296172b3185a2cbb76 renv/cellar/mfrmr/mfrmr_0.4.1.tar.gz | shasum -a 256 -c -
```

同じディレクトリで R を起動し、プロジェクトのライブラリに復元します。
この手順は JASP 0.99 と同じ R 4.5.2（macOS arm64）で確認しています。
初回は mfrmr を同梱ソースからビルドします。

```r
renv::restore(rebuild = "mfrmr")
stopifnot(as.character(packageVersion("mfrmr")) == "0.4.1")
find.package("mfrmr")
```

macOS arm64 でJASP 0.99用ライブラリを新しく作るときは、同じRセッションで次を実行します。`destination` には新規ディレクトリを指定してください。ヘルパーは固定したパッケージをコピーし、そのコピー内のネイティブライブラリをJASP内蔵Rにリンクします。ビルドにはXcode Command Line ToolsとPython 3を使用します。

```r
projectLibrary <- renv::paths$library()
install.packages(".", repos = NULL, type = "source", lib = projectLibrary)
destination <- path.expand("~/Library/Application Support/jaspMfrmr/JASP-0.99-dev")
stopifnot(system2("python3", shQuote(c("tools/prepare-jasp-macos.py", projectLibrary, destination))) == 0)
```
