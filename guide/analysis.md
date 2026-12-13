# Analyze your own ratings

[Quick start](../README.md) · [日本語版](analysis.ja.md) · [Visualization gallery](../gallery/README.md)

Open a scoring sheet in JASP and choose **MFRM & G-theory → Many-Facet Rating Scale Model**. For the [wide writing sheet](../inst/examples/rubric-wide.csv), choose **One column per criterion**. For the [same scores in long format](../inst/examples/rubric-long.csv), choose **One rating column**.

| Field | Wide sheet | Long sheet |
| --- | --- | --- |
| Person ID / Rater ID / Essay or recording ID | `Person` / `Rater` / `EssayID` | Same |
| Other facets | `Task` | `Task`, `Criterion` |
| Criterion score columns or Rating | `Content`, `Organization`, `Language` | `Score` |

In the writing examples, `Person` identifies the writer and `EssayID` identifies one essay by that writer. Two raters scoring the same essay use the same ID. A second essay by the same writer gets a different ID. In the [speaking example](../inst/examples/speaking-wide.csv), assign `Recording` to the same field. If an older sheet calls this column `Performance`, assign that column directly. Select **Inspect assignments without fitting the model** to check the counts and shared work. Check the assignment roster for missing submissions and trace repeated or incomplete records in *Ratings to review*. Both writing sheets give 44 usable ratings for six people and twelve essays. The writing rubric runs from 0 to 3. Use **Specify possible rating range** if a permitted endpoint was never observed.

## Interpret the model results

Open the [writing example for this beta](../inst/examples/start/rubric-wide.jasp). Check **Scoring sheet** and **Model summary** before interpreting the requested comparisons and plots. Expand **Facet measures, separation and thresholds** for estimates and fit, **Person score details** for individual measures or **Rating rows and rater overlap** to trace flagged ratings and inspect the first 12 rows. Interpretations for the saved examples are in the [rating-model help](../inst/help/ratingScale.md#reading-the-saved-examples) and [G-study help](../inst/help/generalizability.md#reading-the-saved-examples).

The default rating scale model (RSM) uses common category thresholds. Select PCM for criterion-specific thresholds or GMFRM (MML) to estimate criterion discrimination as well. Long sheets require a criterion from **Other facets**. Wide sheets use the criterion score columns. [PCM example](../inst/examples/start/criterion-pcm.jasp) · [GMFRM example](../inst/examples/start/criterion-gmfrm.jasp). **Calibration method** defaults to marginal maximum likelihood (MML), including when you open an older analysis. The model summary identifies the engine version and scoring method. This checkout supports known person or script abilities under ordinary RSM or PCM JML, with optional leave-one-benchmark-out panel comparisons. [Open the fixed-ability panel example](../inst/examples/start/benchmark-abilities.jasp). The [rating-scale help](../inst/help/ratingScale.md) and [G- and D-study help](../inst/help/generalizability.md) explain the statistics. Recalculate older saved analyses to display beta results.

### Interpret the Wright map

Choose **Plots → Wright map**. The left histogram shows person counts by ability interval. Raters, other facets and adjacent-category steps use the same vertical logit axis. The right-hand fair-average scale gives the expected rating at each ability when the facets are at their calibration means. The plot labels follow the JASP interface language. Rater IDs and labels from your data keep their original spelling.

## Rater diagnostics

In the development version, choose **Rating diagnostics → Rating counts by person and rater** to see how often each person received each score and how often each rater used it. [Interpret the results](../inst/help/ratingScale.md) · [Compare scoring plans](../inst/help/generalizability.md)

[Try the saved example with diagnostics and person scores](../inst/examples/start/rating-diagnostics.jasp).

| Question | Result |
| --- | --- |
| How severe and how predictable is each rater? | The facet measures table gives severity in logits, SE, rating count, observed mean, Fair(M), infit and outfit. MML offers posterior or plug-in fit. JML uses plug-in fit. The separation table reports model and fit-adjusted indices. High rater reliability means the differences in severity are distinguishable. |
| Is one rater especially severe on one criterion? | **Rating diagnostics → Rater-by-criterion bias (FACETS Table 13)** shows the extra severity in logits, its conditional SE, the number of usable ratings and the Holm-adjusted p value. The [writing example](../inst/examples/start/rubric-bias.jasp) shows how to compare the size of the shift with the evidence for it. |
| Do two raters differ on one criterion? | Open the [heatmap example](../gallery/README.md#extra-severity). Compare raters in **Table 14**, then choose a rater and a criterion to inspect the original ratings. |
| Which ratings should I revisit? | **Unexpected ratings** lists the input row, identifiers, observed and expected ratings, and signed Pearson residual for each flagged rating. |
| Did raters give the same score to the same work? | **Exact agreement between raters** shows observed and model-expected proportions for the same usable pairs. Assign the essay or recording ID so JASP can match the two ratings. |
| How did raters use the rubric? | **Use of rating categories** includes unused categories, counts and the mean finite person measure. The threshold table flags reversals within each fitted scale. |
| Can I use adjusted scores in another analysis? | Select **Save person scores to the data** and enter new column names for the person measure (MML EAP or JML) or Fair(M). The same person receives the same value on each of their input rows. Use one row per person for a person-level correlation or regression. |

### Compare all raters on one scale

Assign **Rater ID** to display **Rater severity (forest plot)**. The most severe rater appears first. A point farther right indicates greater severity. The horizontal line is that rater’s individual 95% interval. The [100-rater example](../inst/examples/start/rater-severity-100.jasp) shows 25 raters per plot on a common logit axis. Use **Advanced panel comparison** when you have a specific contrast between two prespecified groups.

### Compare results with FACETS

FACETS users can start with the facet measures and the Wright map. For an ordinary joint maximum likelihood calibration, select **Calibration method → Joint maximum likelihood (JML)**. In the [JML writing example](../inst/examples/start/rubric-jml.jasp), P01 has a measure of −2.44 logits (model SE 0.87). The same ratings give an EAP of −1.38 logits under MML. The analysis help explains how its fit statistics compare with FACETS Table 7 and which other models and estimators are available in R. [Guide for FACETS users](../inst/help/ratingScale.md#from-facets-to-jasp)

## Compare scores and rater severity

Open the [writing example with a common scoring plan](../inst/examples/start/rubric-comparisons.jasp). The plan gives 25% weight to R01 scoring Content on Essay A and 75% to R02 scoring Language on Essay B. P01 has an observed mean of 1.00, a Fair(M) of 1.11 and a common-plan expected rating of 1.32. Its conditional 95% interval is 0.96 to 1.70 on the 0–3 rubric. It reflects uncertainty in the person's ability with calibration and plan weights held fixed. To enter a custom plan, paste tab-separated facet headers and levels. An optional positive `Weight` column sets the relative contribution of each row.

R01's estimated severity is 1.25 logits above the mean for R02 and R03. The 95% interval (−0.15 to 2.65) includes zero, so the direction of the difference is uncertain. Both panels rated five of the same people. Only two essays were scored by both panels and provide direct links on the same work.

### Inspect residual correlations

The [residual PCA example](../inst/examples/start/rubric-residual-pca.jasp) uses **Plots → Residual PCA (first contrast)**. The criterion pairs each share six people and the first eigenvalue is 1.710. The table also shows when the pairwise residual correlation matrix cannot support a PCA, or when some pairs have no people in common.

## Compare scoring plans

Open the [G-study and D-study example](../inst/examples/start/rubric-planning.jasp) or the [scoring sheet](../inst/examples/rubric-planning.csv). **G-study and D-study** uses observed scores. Choose crossed raters if the same rater pool scores different tasks, or nested raters for task-specific pools. Each scoring occasion needs scores for all fixed criteria. To specify criterion weights, paste columns headed `Criterion` and `Weight`. Check the sum. Using 50, 30 and 20 multiplies scores and SEMs by 100 compared with 0.5, 0.3 and 0.2. If rater numbers refer to different people on each task, select the nested design and check the distinct rater counts below the plans.

In the example, two raters on one task and one rater on two tasks each require two readings per person. Both plans give G = 0.788 for relative decisions. For absolute decisions, Φ is 0.597 and 0.552, respectively. These projections use the fitted design and fixed composite weights (0.5, 0.3 and 0.2).

[Rating model help](../inst/help/ratingScale.md) · [Scoring plan help](../inst/help/generalizability.md) · [Installation](setup.md)
