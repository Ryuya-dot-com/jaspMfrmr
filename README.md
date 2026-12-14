# jaspMfrmr

[日本語版](README.ja.md) · [Visualization gallery](gallery/README.md)

**jaspMfrmr** is a JASP module for analyzing writing and speaking scores. Compare rater severity and explore whether adding a rater or a task would make scores more consistent.

## Install in JASP

[**Download jaspMfrmr 0.2.0 (.JASPModule)**](https://github.com/Ryuya-dot-com/jaspMfrmr/releases/download/v0.2.0/jaspMfrmr_0.2.0_MacOS_arm64.JASPModule) for **JASP Desktop 0.99.0 on an Apple Silicon Mac**.

1. Open **☰ → Preferences → Advanced** in the top left and check **Developer mode**.

   <img src="man/figures/developer-mode.png" width="176" alt="Developer mode checked">

2. Close Preferences and click **+** at the top right. Choose **Install Local Module** at the top of the right panel and open the downloaded `.JASPModule` file.

   <img src="man/figures/install-local-module.png" width="360" alt="Install Local Module button below the blue plus sign">

3. Look for **MFRM & G-theory** in the analysis ribbon. It stays dimmed until you open data.

   <img src="man/figures/mfrmr-ribbon.png" width="143" alt="MFRM &amp; G-theory in the ribbon with data open">

Version 0.2.0 has no installer for Windows, Linux or Intel Macs. The author's catalog still offers 0.1.0. [Other platforms, upgrades and troubleshooting](guide/setup.md)

## Try the writing example

Six writers submitted two essays each. Three raters shared the scoring. The example includes the data and analysis settings.

Download the [writing example (.jasp)](https://raw.githubusercontent.com/Ryuya-dot-com/jaspMfrmr/v0.2.0/inst/examples/start/rubric-wide.jasp) and open it in JASP. In the first table, **Scoring sheet**, look for **44** under **Used ratings**.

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

## Version and license

[jaspMfrmr 0.2.0](https://github.com/Ryuya-dot-com/jaspMfrmr/releases/tag/v0.2.0) uses mfrmr 0.4.3. [Changes since 0.1.0](NEWS.md)

The complete module is distributed under **GPL version 2 or later**. Ryuya Komuro's original code and documentation are also available under the **MIT License**. The MIT option excludes JASP-derived code and JASP screenshots. [Scope and MIT license text](inst/COPYRIGHTS.md)
