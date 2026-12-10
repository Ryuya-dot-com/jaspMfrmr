# Many-Facet Rating Scale Model

## Which ratings entered the analysis?

Compare **Rating cells** and **Used** in *Scoring sheet*. A zero within the rubric range is a valid rating. A blank is a missing rating and is omitted. Trace omissions to their input rows in *Omitted ratings and repeated entries*. An allowed category can have zero observations. If a rubric endpoint was never observed, enter the endpoints under *Specify possible rating range*.

The scoring sheet appears first in both layouts. For long data, choose **Show rating rows and rater overlap** to inspect the assignments. Expand **Input row details** to see the first 12 rating rows. **Person score details** shows EAP and posterior SD under MML, or the person measure and model SE under JML, along with person fit. When **Person fair averages** is selected, its table gives rating counts, observed means and Fair(M) for each person.

## Interpreting the Wright map

Select **Wright map** under **Plots**. The bars on the left count persons in each ability interval. Read person, rater, task and criterion locations against the same vertical logit axis. In the step column, each label identifies two adjacent categories. Its point marks the common threshold relative to the element location. The fair-average scale on the right gives the expected rating at each ability with the facets at their calibration means.

## Did the raters score the same work?

One person can submit several essays or recordings. Assign a performance ID that both raters use for the same work within that person. Compare *Shared persons* with *Shared performances* in *Rater overlap*. Identify the work in *Performances scored by multiple raters*. Missing performance IDs on either side leave shared performances unknown. Zero shared performances means no direct overlap on work. Links through other persons or facets may still support a model comparison.

## How severe is each rater?

Assign **Rater ID** to display **Plots → Rater severity (forest plot)**. Each point is the rater’s estimate from the facet measures table. Points farther right indicate greater severity. The dashed line marks zero on the calibration scale. Horizontal lines are individual 95% Wald intervals, calculated as the estimate ± 1.96 model SEs. Raters are ordered from most to least severe. Each plot contains up to 25 raters and uses the same horizontal scale.

To estimate a particular difference, use **Advanced panel comparison**. Its interval uses the covariance of the rater estimates. Overlap between two individual intervals does not test their difference.

## How do two prespecified panels compare?

*Rater severity contrast (A minus B)* subtracts B's mean severity from A's, weighting raters equally within each panel. **A positive estimate points to greater severity in A**, hence a lower expected rating under otherwise identical conditions. Read the shared-performance count, 95% interval and inference status together. Few shared performances give limited direct evidence. An interval containing zero leaves the direction uncertain. If inference is withheld, read the reason before drawing a conclusion.

## Why are there three scores for one person?

- **Observed mean** averages the usable ratings the person actually received.
- **Fair(M)** is the model-expected rating at that person's measure with the facets at their mean locations.
- **Common-plan mean** is the expected rating under the same weighted combinations of raters, tasks and criteria for everyone. The *Common rating plan* table lists those combinations and weights.

All three use the original rating scale. The conditional 95% bounds transform uncertainty about the person's ability into an interval for the **common-plan expected rating**, keeping calibration and plan weights fixed. MML uses a normal approximation based on the EAP and posterior SD. JML uses the person measure and its model SE. They exclude calibration uncertainty and the variation of individual future ratings.

## What should I revisit in the residual plot?

First-component loadings can suggest criteria whose ratings move together after accounting for the model. Their signs can be reversed together. Revisit the original ratings for those criteria. If a group has no plot, read its status in *Residual PCA: first contrast* for limitations of overlap or of the correlation matrix.

## How should I report rater fit and separation?

The facet measures table puts severity, model SE, number of ratings, observed mean and Fair(M) alongside infit and outfit mean squares. Under the model, mean squares near 1 indicate the expected residual variation. Infit gives more weight to informative ratings. Outfit is sensitive to unexpected ratings far from the person's expected score. MML integrates over the person posterior by default. JML always uses plug-in fit. Choose **Plug-in mean squares (Table 7 style)** to evaluate fit at the fitted person scores. Report the method and the version from the model summary.

**Separation and reliability** summarizes each facet. For raters, separation is the estimated SD of severity after correction for measurement error divided by the root mean squared SE. Reliability is the corrected variance divided by observed variance. A high value means that raters' severities are distinguishable. The Real columns use fit-inflated SEs. Person EAP separation uses the variance of EAPs and mean posterior variance. For JML persons the variance of finite measures is corrected for mean squared model SE. An undefined index is left blank.

## Which ratings and categories warrant a second look?

**Unexpected ratings** lists ratings with absolute Pearson residual at least 2. A positive residual means the observed rating exceeded the expected rating. Use the input row and IDs to find the original work. **Use of rating categories** includes all declared categories within each criterion for wide data or each facet level for long data. Counts use retained ratings, and the mean counts the finite person measure once per rating. A threshold reversal means the next estimated step lies below the preceding one. Consider the counts, uncertainty and rubric descriptors together.

## Is a rater especially severe on one criterion?

Select **Rating diagnostics → Rater-by-criterion bias** and assign a **Rater ID**. With one score column per criterion, the column names identify the criteria. With one rating column, assign the criterion ID to **Other facets**, then select that column under the bias option. The table uses the current MML or JML fit.

Each row compares a rater's scores on one criterion with the scores expected from the additive model. **Positive extra severity** means lower ratings than expected. The observed minus expected difference is measured in rubric points. The local severity estimate and its conditional SE are in logits. The SE and cell tests hold person and facet estimates fixed. Read the number of ratings and the Holm-adjusted p value across the tested cells before choosing work to reread.

In the saved JML writing example, R01's five Language ratings average 0.37 points below expectation. The local estimate is +1.71 logits (SE 1.01). The unadjusted p is .165 and the Holm-adjusted p is 1.00 across nine cells. The direction suggests which ratings to revisit, while the uncertainty leaves the evidence for extra severity inconclusive.

This comparison needs usable ratings from at least two raters and two criteria. Only cells with usable ratings appear. For a cell consisting entirely of minimum or maximum ratings, the engine adjusts the local total by 0.3 points towards the interior and the row is marked. A single usable rating leaves the cell's p value blank. If calibration is withheld, the table explains the reason.

## How often did two raters agree on the same work?

Give each essay or recording a common performance ID across raters. The paired unit comprises person, performance and all other model facets, including the criterion. Records with missing unit IDs are excluded. Duplicate scores by one rater on one unit require an occasion identifier or correction. Both proportions use the same pairs. The expected exact agreement sums the products of the two raters' fitted category probabilities.

When panels rate different cohorts, differences in proficiency can resemble rater severity. Shared essays directly link the panels. Read their number, content and representativeness alongside the interval. A shared person who submitted different essays supplies a different kind of link. MML assumes a common person population. Ordinary JML relies on links in the observed assignments. Its panel table also counts shared people with a nonextreme total, whose ratings can contribute to calibration.

## How do I use a score in another analysis?

Under **Save person scores to the data**, enter a new column name for the person measure (EAP under MML or the finite JML estimate, in logits), Fair(M) (rubric points), or both. Scores follow the person ID in each original row. People without a usable estimate receive missing values. If a change to the input prevents scoring, the score columns are cleared. Correct the input to recalculate them. Use one record per person for a person-level correlation or regression; repeated score rows would give more weight to people with more ratings.

## From FACETS to JASP

Open your ratings as a long or criterion-wide scoring sheet and assign the columns. **Facet measures** brings together measures in logits, model SE, rating counts, observed means, Fair(M), infit and outfit. **Plots → Wright map** places persons and facets on a common scale. The beta reads the scoring data through JASP. It has no importer for a FACETS control file.

For a Table 7 comparison, select **Calibration method → Joint maximum likelihood (JML)**. This fits an unanchored rating scale model with shared thresholds and plug-in infit and outfit. A person with only minimum or only maximum ratings has no finite unadjusted JML estimate. Their ratings count in the scoring sheet but do not calibrate the facets. The summary gives the calibration count. Match rating rows, scale origin, directions, category bounds, anchors and extreme-score handling when comparing with FACETS. The default MML estimates person EAPs. Choosing plug-in fit under MML keeps that calibration.

**Rater severity contrast** compares overall severity, averaged across the raters in each panel. **Rater-by-criterion bias** gives local cell estimates corresponding to FACETS Table 13. For pairwise cell contrasts (Table 14), a joint interaction model, or separate criterion thresholds (PCM), use the mfrmr R engine. In version 0.4.1 the engine supports MML, JML and CML for RSM and PCM. GMFRM additionally estimates discrimination and supports MML and ordinary JML. [Estimation in mfrmr 0.4.1](https://github.com/Ryuya-dot-com/mfrmr/blob/v0.4.1/man/fit_mfrm.Rd) · [Two-facet bias analysis](https://github.com/Ryuya-dot-com/mfrmr/blob/v0.4.1/man/estimate_bias.Rd)

## References

For an introduction to distinguishing rater severity from other rater effects, see Myford and Wolfe (2003). [Detecting and measuring rater effects using many-facet Rasch measurement, Part I](https://pubmed.ncbi.nlm.nih.gov/14523257/)

The JASP results include software citations for the application, module and estimation engine, with the versions used for this analysis.
