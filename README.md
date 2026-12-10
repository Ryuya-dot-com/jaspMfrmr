# MFRM & G-theory for JASP

[日本語の利用案内](README.ja.md)

Use many-facet Rasch measurement (MFRM) and generalizability theory (G-theory) to estimate how strongly raters differ in severity, see how a person's expected rating changes under a common scoring plan, and compare the precision of alternative rating designs. The module accepts one row per rating or a scoring sheet with one column per rubric criterion. The interface and analysis help are available in English and Japanese.

![Wright map for the six writers and three raters in the example](man/figures/wright-map.png)

The writing example, plotted in the beta. The bars on the left count writers at each ability level. In the **Rater** column, a higher position indicates a more severe rater.

## Start with the saved writing example

1. Install the module in JASP Desktop 0.99.0. The [module catalog](https://ryuya-dot-com.github.io/jaspMfrmr/) provides version **0.1.0** for Windows x64 and Apple Silicon Macs. In **Preferences → Advanced**, enable **Developer mode** and set **Module library URL** to `https://ryuya-dot-com.github.io/jaspMfrmr/`. Open **+** in the analysis ribbon and install **Many-Facet Rasch**.
2. Download the [writing example for 0.1.0](https://raw.githubusercontent.com/Ryuya-dot-com/jaspMfrmr/v0.1.0/inst/examples/rubric-wide.jasp) and open it in JASP. Its column assignments and results are already saved.
3. Read **Scoring sheet**. The 15 input rows contain 45 rating cells. JASP uses 44. **Omitted ratings and repeated entries** identifies the blank Organization score on data row 7. The zero on row 1 counts as a rating.
4. Read **Rater overlap**. Each pair of raters scored four of the same people, but only one of the same essays. A person can contribute two different essays. **Performances scored by multiple raters** identifies the actual shared work.

## Interpret the beta results

The local beta appears in the ribbon as **MFRM & G-theory** and also uses version **0.1.0**. Its **Rating diagnostics** and **Save person scores to the data** controls identify this build. To install it, enable **Developer mode**, choose **+ → Install Local Module**, and select the `.JASPModule` file for your platform. Open the [saved rater diagnostics and score columns](inst/examples/rating-diagnostics.jasp) in the beta to inspect the tables and the two person-level variables in the data sheet.

Open the [annotated writing example for this beta](inst/examples/rubric-wide.jasp). Read **Scoring sheet**, **Model summary**, **Facet measures**, then **Separation and reliability**. Expand **Person score details** for individual measures and **Input row details** to check the first 12 rating rows. The writing, rater comparison, diagnostic and scoring-plan examples include English and Japanese notes in the results.

| Question | Result |
| --- | --- |
| How severe and how predictable is each rater? | The facet measures table gives severity in logits, SE, rating count, observed mean, Fair(M), infit and outfit. MML offers posterior or plug-in fit. JML uses plug-in fit. The separation table reports model and fit-adjusted indices. High rater reliability means the differences in severity are distinguishable. |
| Is one rater especially severe on one criterion? | **Rating diagnostics → Rater-by-criterion bias** shows the extra severity in logits, its conditional SE, the number of usable ratings and the Holm-adjusted p value. The [writing example](inst/examples/rubric-bias.jasp) shows how to compare the size of the shift with the evidence for it. |
| Which ratings should I revisit? | **Unexpected ratings** lists the input row, identifiers, observed and expected ratings, and signed Pearson residual for each flagged rating. |
| Did raters give the same score to the same work? | **Exact agreement between raters** shows observed and model-expected proportions for the same usable pairs. Supply a performance ID to identify the work. |
| How did raters use the rubric? | **Use of rating categories** includes unused categories, counts and the mean finite person measure. The common threshold table flags reversals in the estimated steps. |
| Can I use adjusted scores in another analysis? | Select **Save person scores to the data** and enter new column names for the person measure (MML EAP or JML) or Fair(M). The same person receives the same value on each of their input rows. Use one row per person for a person-level correlation or regression. |

The rating scale model uses common category thresholds. **Calibration method** defaults to marginal maximum likelihood (MML), including when you open an older analysis. The model summary identifies the engine version and scoring method. The beta pins the mfrmr 0.4.1 release tag and commit in its lockfile. The [rating-scale help](inst/help/ratingScale.md) and [G- and D-study help](inst/help/generalizability.md) explain the statistics. Recalculate older saved analyses to display beta results.

FACETS users can start with the facet measures and the Wright map. For an ordinary joint maximum likelihood calibration, select **Calibration method → Joint maximum likelihood (JML)**. In the [JML writing example](inst/examples/rubric-jml.jasp), P01 has a measure of −2.44 logits (model SE 0.87). The same ratings give an EAP of −1.38 logits under MML. The analysis help explains how its fit statistics compare with FACETS Table 7 and which other models and estimators are available in R. [Guide for FACETS users](inst/help/ratingScale.md#from-facets-to-jasp)

### Compare all raters on one scale

Assign **Rater ID** to display **Rater severity (forest plot)**. The most severe rater appears first. A point farther right indicates greater severity. The horizontal line is that rater’s individual 95% interval. The [100-rater example](inst/examples/rater-severity-100.jasp) shows 25 raters per plot on a common logit axis. Use **Advanced panel comparison** when you have a specific contrast between two prespecified groups.

## Work with your own ratings

Open a scoring sheet in JASP and choose **MFRM & G-theory → Many-Facet Rating Scale Model**. For the [wide writing sheet](inst/examples/rubric-wide.csv), choose **One column per criterion**. For the [same scores in long format](inst/examples/rubric-long.csv), choose **One rating column**.

| Field | Wide sheet | Long sheet |
| --- | --- | --- |
| Person ID / Rater ID / Performance ID | `Person` / `Rater` / `Performance` | Same |
| Other facets | `Task` | `Task`, `Criterion` |
| Criterion score columns or Rating | `Content`, `Organization`, `Language` | `Score` |

Use the same performance ID when different raters score the same essay or recording by the same person. Select **Inspect assignments without fitting the model** to check the counts and shared work. Both writing sheets give 44 usable ratings for six people and twelve essays. The writing rubric runs from 0 to 3. Use **Specify possible rating range** if a permitted endpoint was never observed.

### Interpret the Wright map

Choose **Plots → Wright map**. The left histogram shows person counts by ability interval. Raters, other facets and adjacent-category steps use the same vertical logit axis. The right-hand fair-average scale gives the expected rating at each ability when the facets are at their calibration means. The plot labels follow the JASP interface language. Rater IDs and labels from your data keep their original spelling.

### Compare scores and rater severity

Open the [writing example with a common scoring plan](inst/examples/rubric-comparisons.jasp). The plan gives 25% weight to R01 scoring Content on Essay A and 75% to R02 scoring Language on Essay B. P01 has an observed mean of 1.00, a Fair(M) of 1.11 and a common-plan expected rating of 1.32. Its conditional 95% interval is 0.96 to 1.70 on the 0–3 rubric. It reflects uncertainty in the person's ability with calibration and plan weights held fixed. To enter a custom plan, paste tab-separated facet headers and levels. An optional positive `Weight` column sets the relative contribution of each row.

R01's estimated severity is 1.25 logits above the mean for R02 and R03. The 95% interval (−0.15 to 2.65) includes zero, so the direction of the difference is uncertain. Both panels rated five of the same people. Only two essays were scored by both panels and provide direct links on the same work.

### Inspect residual correlations

The [residual PCA example](inst/examples/rubric-residual-pca.jasp) uses **Plots → Residual PCA (first contrast)**. The criterion pairs each share six people and the first eigenvalue is 1.710. The table also shows when the pairwise residual correlation matrix cannot support a PCA, or when some pairs have no people in common.

### Compare scoring plans

Open the [G-study and D-study example](inst/examples/rubric-planning.jasp) or the [scoring sheet](inst/examples/rubric-planning.csv). **G-study and D-study** uses observed scores. Choose crossed raters if the same rater pool scores different tasks, or nested raters for task-specific pools. Each scoring occasion needs scores for all fixed criteria. To specify criterion weights, paste columns headed `Criterion` and `Weight`.

In the example, two raters on one task and one rater on two tasks each require two readings per person. Both plans give G = 0.788 for relative decisions. For absolute decisions, Φ is 0.597 and 0.552, respectively. These projections use the fitted design and fixed composite weights (0.5, 0.3 and 0.2).

## Build from a checkout

Run `renv::restore()` at the repository root. The beta pins mfrmr 0.4.1 at commit `05596cd20a3c11001a348351a1f5373d4f6e9044`. For the original [catalog release](https://github.com/Ryuya-dot-com/jaspMfrmr/releases/tag/v0.1.0), use the corresponding tagged source and instructions.

To prepare a development library for JASP 0.99 on Apple Silicon, use R 4.5.2, Python 3 and the Xcode Command Line Tools. Run the following in the restored project.

```r
projectLibrary <- renv::paths$library()
install.packages(".", repos = NULL, type = "source", lib = projectLibrary)
destination <- path.expand("~/Library/Application Support/jaspMfrmr/JASP-0.99-0.1.0-beta")
stopifnot(system2("python3", shQuote(c("tools/prepare-jasp-macos.py", projectLibrary, destination))) == 0)
```

In **Preferences → Advanced**, enable **Developer mode** and **Enable renv mode**. Set **Project library** to the prepared library and **Module name** to `jaspMfrmr`, then choose **Install Developer Module**. The [48-person example](inst/examples/many-facet-rating-scale.jasp) includes 768 ratings.

After editing Japanese translations, rebuild the QML catalog with `lrelease po/QML-ja.po -qm inst/qml/translations/jaspMfrmr-ja.qm` and the R catalog with `msgfmt --check po/R-ja.po -o inst/po/ja/LC_MESSAGES/R-jaspMfrmr.mo`.

## Test saved analyses

With the test dependencies installed and jaspTools configured, run `Rscript tests/testthat.R` from the checkout. The tests reopen the distributed examples and a panel comparison saved in 0.1.0. To regenerate full table expectations from the examples, run `Rscript tools/generate-example-tests.R`. It prints the directory containing the generated files.

When building a Desktop bundle, use the `jaspBase` and `jaspGraphs` commits recorded together in `renv.lock`. After installing the bundle, run `python3 tools/check-wright-map.py /path/to/JASP`. It turns on the Wright map in a copy of the speaking example, checks that Desktop saved a new PNG, and reopens the file.
