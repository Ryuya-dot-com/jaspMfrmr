# jaspMfrmr 0.1.0

JASP の **Many-Facet Rasch → Many-Facet Rating Scale Model** で、採点票の割当を点検し、多相ラッシュ評定尺度モデルを実行できます。**One rating column** は1行1評定、**One column per criterion** は1行に1人の評価者が同じ答案に付けた観点別の評点を並べる形式です。

| 入力 | 割り当てる列 |
| --- | --- |
| Person ID | 採点される受験者・対象者の識別子 |
| Rater ID | 評価者。指定するとモデルと割当表の両方で使用 |
| Performance ID | 受験者内で同じ作文・録音を識別するID。共有答案を数えるときに指定 |
| Other facets | 課題などの識別子。ロング形式では観点もここに指定 |
| Rating / Criterion score columns | ロングでは評点1列、ワイドでは観点ごとの整数評点列。順序尺度のカテゴリラベルには数値を使う |

### 作文の採点票で試す

[設定と結果を保存した JASP 例](inst/examples/rubric-wide.jasp)を開くと、入力表・共有答案・推定結果をすぐ確認できます。

[ワイドの採点票](inst/examples/rubric-wide.csv)を開き、Person ID に `Person`、Rater ID に `Rater`、Performance ID に `Performance`、Other facets に `Task` を指定します。**One column per criterion** を選び、`Content`・`Organization`・`Language` を観点得点列に入れます。この例の規準は0～3点です。[同じデータのロング版](inst/examples/rubric-long.csv)では `Criterion` を Other facets に加え、`Score` を Rating に指定します。

**Inspect assignments without fitting the model** で推定前に割当を点検できます。ワイドの15入力行は45評定セルに対応し、7行目の空欄1件を除いた44件（6人・12答案・3評価者）が使われます。1行目の0点は有効です。各評価者ペアが共通に採点した受験者は4人、同じ答案は1件です。共有答案の表で答案と評価者を確認できます。答案IDを省略した場合や比較対象の評価者に答案IDの欠測がある場合、共有答案数は不明です。ロング形式では **Show scoring sheet and rater overlap** で同じ表を表示できます。

各ファセットに共通の閾値を置き、MMLで較正します。評定尺度の両端は観測値から取得します。採点規準の最低点・最高点が観測されていない場合は **Specify possible rating range** で指定できます。

結果には推定に使用した評定数、連結成分数、全評定が最低点または最高点だった人数、収束・推論の状態が表示されます。推論可能な場合は受験者のEAPと事後標準偏差、ファセット測度とモデル標準誤差、共通閾値が表示されます。Wright map と Category probability curves は同じ推定結果から追加できます。

### 個人の調整後評点と評価者差を読む

[比較設定を保存した作文例](inst/examples/rubric-comparisons.jasp)では、**Person fair averages** で各受験者の評定数、観測平均、平均的なファセット位置でのモデル期待評点 Fair(M) を確認できます。**Score everyone on a common rating plan** を選ぶと、全員を同じ条件で採点した場合の期待評点も並びます。観測された評価者・課題・観点の組合せを均等に扱うか、**Specify combinations and weights** で計画を指定します。表計算ソフトから、各ファセットを列にした表を見出し付きで貼り付けます。列名と水準名は分析で使用した表記に合わせます。任意の `Weight` 列には正の重みを指定し、省略すると各行が等重みになります。出力には合計1に換算した重みが残ります。

例では「R01・Essay A・Content」に25%、「R02・Essay B・Language」に75%を割り当てています。P01 の観測平均は1.00点、Fair(M) は1.11点、この計画での期待評点は1.32点です（0～3点）。95%区間［0.96, 1.70］は、較正値と計画の重みを固定し、本人の能力の事後不確実性を期待評点に換算したものです。

**Compare rater or panel severity (A minus B)** では、Rater ID の水準から左右のパネルを選びます。各側1人なら評価者どうしの比較です。例では R01 と R02・R03 の平均の厳しさの差が +1.25 logits、95%区間は［−0.15, 2.65］です。正値は A の方が厳しい向きです。この例には両側が採点した受験者5人・同じ答案2件があり、区間は差ゼロを含みます。答案IDが欠けた場合の共有答案数は不明です。パネルが非連結で差を推定できない場合は、表の Inference status に理由が表示されます。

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
destination <- path.expand("~/Library/Application Support/jaspMfrmr/JASP-0.99-0.1.0")
stopifnot(system2("python3", shQuote(c("tools/prepare-jasp-macos.py", projectLibrary, destination))) == 0)
```
