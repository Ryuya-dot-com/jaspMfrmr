# jaspMfrmr

[日本語版](README.ja.md) · [Visualization gallery](gallery/README.md)

**jaspMfrmr** is a JASP module for analyzing writing and speaking scores. Compare rater severity and explore whether adding a rater or a task would make scores more consistent.

[**jaspMfrmr 0.2.0**](https://github.com/Ryuya-dot-com/jaspMfrmr/releases/tag/v0.2.0) uses mfrmr 0.4.3. [Installation instructions](guide/setup.md) · [Changes since 0.1.0](NEWS.md)

## Try the writing example

Six writers submitted two essays each. Three raters shared the scoring. The example includes the data and analysis settings.

1. [Install jaspMfrmr 0.2.0](guide/setup.md) in JASP. Look for **MFRM & G-theory** in the analysis ribbon.
2. Download the [writing example (.jasp)](inst/examples/start/rubric-wide.jasp) and open it in JASP. JASP calculates the results in your interface language.

## Interpret the results

| Question | Where to look | What the example shows |
| --- | --- | --- |
| Do zeros and blanks count? | Scoring sheet | JASP included zero scores and skipped one blank cell, leaving 44 ratings for analysis. |
| Did the raters score the same essays? | Expand **Rating rows and rater overlap** | R01 and R02 scored four of the same writers. Only one essay, E03, was scored by both. |
| Which rater was most severe? | Wright map | R01 appears at the top of the Rater column, indicating the highest estimated severity. |

## Explore the plots

| [Wright map](gallery/README.md#wright-map) | [Category probability curves](gallery/README.md#category-probability-curves) | [D-study plan comparison](gallery/README.md#d-study-plan-comparison) |
| :---: | :---: | :---: |
| [![Six writers and three raters share a logit scale. R01 is highest in the Rater column.](gallery/wright-map.png)](gallery/README.md#wright-map) | [![Four curves for ratings 1 to 4. Categories 2 and 3 peak in the middle of the scale.](gallery/category-curves.png)](gallery/README.md#category-probability-curves) | [![Plans A and B have the same G coefficient. Plan A has a higher Phi coefficient.](gallery/d-study.png)](gallery/README.md#d-study-plan-comparison) |

[Use your own data](guide/analysis.md) · [Compare scoring plans](guide/analysis.md#compare-scoring-plans) · [Build from source](guide/setup.md#build-from-a-checkout)
