# jaspMfrmr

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
