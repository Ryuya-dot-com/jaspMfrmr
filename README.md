# jaspMfrmr 0.1.0

JASP の **Many-Facet Rasch → Many-Facet Rating Scale Model** で、採点票の割当を点検し、多相ラッシュ評定尺度モデルを実行できます。**One rating column** は1行1評定、**One column per criterion** は1行に1人の評価者が同じ答案に付けた観点別の評点を並べる形式です。

| 入力 | 割り当てる列 |
| --- | --- |
| Person ID | 採点される受験者・対象者の識別子 |
| Rater ID | 評価者。指定するとモデルと割当表の両方で使用 |
| Performance ID | 受験者内で同じ作文・録音を識別するID。共有答案を数えるときに指定 |
| Other facets | 課題などの識別子。ロング形式では観点もここに指定 |
| Rating / Criterion score columns | ロングでは評点1列、ワイドでは観点ごとの整数評点列。順序尺度のカテゴリラベルには数値を使う |

### 日本語で初回試用を実施する

JASP の「設定 → 言語」で日本語を選びます。「多相ラッシュ」から分析を開き、フォーム上部のヘルプ（ⓘ）を押すと、その分析の日本語ヘルプが開きます。英語で保存した例は、実施者が試用前に分析を再計算し、結果の表見出しも日本語になったことを確認してください。画面の言語を変えても、データの列名・水準名、貼り付ける見出し `Criterion` と `Weight` は元の表記を使います。

- **Phase A** は[試用者の4課題](inst/first-trial/phase-a.docx)から始めます。最初の課題は[作文 CSV](inst/examples/rubric-wide.csv)を使い、スピーキング担当者には[スピーキング CSV](inst/examples/speaking-wide.csv)も選べます。残りの3課題では、下記の作文の得点比較・残差 PCA・採点計画の保存例を使います。
- **Phase B** は4課題の観察を終えてから、[追加表示についての課題票](inst/first-trial/phase-b.docx)と[試用者用の2図](inst/first-trial/phase-b-figures.png)を一緒に渡します。課題1でスピーキングを使った人にも、左図で答案IDを探せるように[作文 CSV](inst/examples/rubric-wide.csv)を渡します。[観察者用の記録・照合シート](inst/first-trial/observer.docx)には課題別の根拠、案内前後の発言、S1〜S3 と再試用結果を記入できます。
- [スピーキングの保存例](inst/examples/speaking-wide.jasp)には、同じ CSV のデータ、列の割当、採点票の点検結果と調整後評点があります。録音は写真描写（Picture）と意見陳述（Opinion）の2課題で、課題達成度・流暢さ・明瞭さを各0〜3点で採点する合成例です。無誘導の入力課題では CSV を渡し、保存例は照合に使います。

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

### 残差の主成分を読む

**Plots → Residual PCA (first contrast)** を選ぶと、受験者を行、各ファセットの水準または採点条件の組合せを列として、セル内で平均した標準化残差の相関から第1主成分負荷量を描きます。**Each facet separately** は例えば内容・構成・言語の残差を比較し、**Joint rating contexts** は評価者・課題・観点の組合せを比較します。表には第1固有値と、列の対ごとの共有受験者数の最小・最大が出ます。負荷量の符号は反転可能で、図は残差のまとまりを探索するために使います。

[残差 PCA の保存例](inst/examples/rubric-residual-pca.jasp)では、観点別で全ペアが6人を共有し、第1固有値は1.710です。評価者別はペアごとの相関から作った行列が半正定値にならず、組合せ別には共有受験者が0人のペアがあります。計算できないグループは理由を表示します。

### 一般化可能性と採点計画を比較する

**Many-Facet Rasch → Generalizability and Decision Studies** は観測評点を使う独立した分析です。[採点計画を比較する JASP 例](inst/examples/rubric-planning.jasp)または[合成採点票](inst/examples/rubric-planning.csv)で、受験者・評価者・課題を割り当て、毎回採点する観点を指定します。観点ワイドでは1行を1採点機会として扱います。評点ロングでは同一受験者・評価者・課題の行を観点で対応づけ、同じ組合せに複数の答案があれば Performance ID で区別します。全観点とモデルIDがそろった採点機会を使い、除外数を表示します。

評価者・課題を一般化の対象とし、同じ評価者プールが複数課題を採点する交差計画、または課題ごとに評価者プールを分ける入れ子計画を選びます。観点は固定し、既定では等重みの平均を使います。**Specify fixed criterion weights** では見出し `Criterion` と `Weight` を付けた2列を貼り付け、各観点に正の重みを指定します。入力した重みのまま合成するので、合計1なら加重平均です。観点間の共分散を含む Henderson 法の分散成分を推定し、負の生推定値は表に残して計画の予測には0を使います。

例は20人・3評価者・3課題で、内容・構成・言語の重みは0.5・0.3・0.2です。計画 A（2評価者 × 1課題）と B（1評価者 × 2課題）は、どちらも1人あたり答案を読むのが2回、観点評定が6件です。順位づけの G は両案で0.788、絶対評価の Φ は A で0.597、B で0.552でした。この割当と合成得点についての点予測です。課題数を変えると、1人から得る答案の数も変わります。表には相対・絶対 SEM、係数が未定義の場合はその理由も表示します。

## JASPで開く

1. JASP 0.99 の **Preferences → Advanced** で **Developer mode** と **Enable renv mode** を有効にします。
2. **Project library** にJASP用ライブラリのディレクトリを、**Module name** に `jaspMfrmr` を入力します。
3. モジュールメニューの **Install Developer Module** で読み込みます。[同梱の分析例](inst/examples/many-facet-rating-scale.jasp) を開くと、合成データ48人・768評定の列割り当て、4表、2図を確認できます。

## 同梱エンジンの復元

[jaspMfrmr v0.1.0](https://github.com/Ryuya-dot-com/jaspMfrmr/releases/tag/v0.1.0) の **Source code (zip)** を展開するか、リポジトリの `v0.1.0` をチェックアウトしてください。そのディレクトリにモジュール、`renv.lock`、および `renv/cellar/mfrmr/mfrmr_0.4.1.tar.gz` がそろいます。同梱するエンジンは [mfrmr v0.4.1 の配布ソース](https://github.com/Ryuya-dot-com/mfrmr/releases/tag/v0.4.1) と同一です。

プロジェクト直下で次のコマンドを実行すると、アーカイブの内容を照合できます。

```sh
printf '%s  %s\n' 21ec75e2555a44a8f2c8bf826fd952e515315c8e1e6ccde57641017d4136a208 renv/cellar/mfrmr/mfrmr_0.4.1.tar.gz | shasum -a 256 -c -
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
destination <- path.expand("~/Library/Application Support/jaspMfrmr/JASP-0.99-0.1.0-release")
stopifnot(system2("python3", shQuote(c("tools/prepare-jasp-macos.py", projectLibrary, destination))) == 0)
```

日本語訳を編集した場合は、開発ツリーの直下で Qt Linguist の `lrelease po/QML-ja.po -qm inst/qml/translations/jaspMfrmr-ja.qm` と GNU gettext の `msgfmt --check po/R-ja.po -o inst/po/ja/LC_MESSAGES/R-jaspMfrmr.mo` を実行してから導入します。
