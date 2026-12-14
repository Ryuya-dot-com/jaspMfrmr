# jaspMfrmr

[English](README.md) · [可視化ギャラリー](gallery/README.ja.md)

**jaspMfrmr** は、作文やスピーキングの採点結果を分析する JASP の追加モジュールです。評価者によって採点の厳しさがどう違うか、評価者や課題を増やすと得点がどれくらい安定するかを調べられます。

[**jaspMfrmr 0.2.0**](https://github.com/Ryuya-dot-com/jaspMfrmr/releases/tag/v0.2.0) は mfrmr 0.4.3 を使います。[導入手順](guide/setup.ja.md)・[0.1.0 からの変更点（英語）](NEWS.md)

## 作文の例を試す

6人が2枚ずつ書いた作文を、3人の評価者が分担して採点した例です。データと分析設定はファイルに入っています。

1. [0.2.0 の導入手順](guide/setup.ja.md)に沿って、JASP に **MFRM & 一般化可能性理論** を追加します。
2. [作文の採点例（.jasp）](inst/examples/start/rubric-wide.jasp)をダウンロードして JASP で開きます。JASP の表示言語で結果が計算されます。

## 結果を解釈する

| 知りたいこと | 確認する場所 | この例で分かること |
| --- | --- | --- |
| 空欄や0点はどう扱われたか | 採点票 | 45個の入力欄のうち、空欄は1つです。0点を含む44件の評点が分析に使われました。 |
| 同じ答案を採点したか | 「評定の明細と評価者間の重なり」を展開 | R01 と R02 は同じ4人の作文を採点しました。2人とも採点した答案は E03 の1枚だけです。 |
| 誰が最も厳しく採点したか | ライトマップ | 評価者の列では R01 が一番上にあります。この例では R01 が最も厳しいと推定されます。 |

## 図から探す

| [ライトマップ](gallery/README.ja.md#ライトマップ) | [カテゴリー確率曲線](gallery/README.ja.md#カテゴリー確率曲線) | [採点計画の比較](gallery/README.ja.md#採点計画の比較) |
| :---: | :---: | :---: |
| [![受験者6人と評価者3人を同じ尺度に配置。Rater 列では R01 が最も高い。](gallery/wright-map-ja.png)](gallery/README.ja.md#ライトマップ) | [![1～4点の確率曲線。中央付近で2点と3点の確率が高くなる。](gallery/category-curves-ja.png)](gallery/README.ja.md#カテゴリー確率曲線) | [![A案とB案で G 係数は同じ。Φ 係数はA案のほうが高い。](gallery/d-study-ja.png)](gallery/README.ja.md#採点計画の比較) |

[自分の採点票を使う](guide/analysis.ja.md) · [採点計画を比較する](guide/analysis.ja.md#採点計画を比較する) · [開発者向けの手順](guide/setup.ja.md#ソースから導入する)
