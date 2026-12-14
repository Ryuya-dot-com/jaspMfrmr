# Many-Facet Rating Scale Model

## From the scoring sheet to the measures

1. Assign the person ID, rater ID and rating. For a sheet with a score column for each criterion, choose **One column per criterion** and assign those columns. If a rubric runs from 1 to 5 and either endpoint is absent from the entire sheet, enter 1 and 5 under **Specify possible rating range**.
2. Check the number of used ratings in **Scoring sheet** and the inference status in **Model summary**. To compare with FACETS Table 7, select **Calibration method → Joint maximum likelihood (JML)** and match the rating rows, origin, direction, anchors and extreme-score handling.
3. Select **Rating diagnostics → Rating counts by person and rater**. Read across a person's row. Counts of 6, 0, 5, 0, 5 for scores 1 through 5 mean that the person received only 1s, 3s and 5s. Counts of 0, 0, 0, 16, 0 mean that all 16 ratings were 4. Four is inside this scale, so repeated 4s alone do not prevent a finite ordinary JML person measure.

The counts are also available under **Inspect assignments without fitting the model**. Assign a unique script ID as the person ID to count ratings by script. If a rater never used 5, read their overall severity in **Facet measures** or the rater plot. If everyone received 4 on one criterion, check **Use of rating categories** for that criterion. RSM shares its thresholds with the other criteria. PCM and GMFRM can withhold inference when there are too few observed categories to estimate the criterion's own thresholds.

## Are any submissions missing?

Select **Inspect assignments without fitting the model**. Match the person, work, rater and task against the assignment roster. The sheet cannot count an absent row. Entering the same three-criterion sheet twice adds two rows containing six retained ratings. The row count can look correct even when another rater has yet to submit.

If an assigned work ID is blank, a score can count while the number of shared works for an affected pair remains unknown. Check the source row in *Ratings to review* and restore the ID from the original before matching work. Without an ID column the module cannot identify duplicate work.

## Shared essays or recordings and fixed anchors

For a common-paper design, assign the person ID, rater ID and essay or recording ID. Select the raters for panels A and B and enable **List essays or recordings scored by both panels**. Each row identifies one essay or recording by one person that both panels scored. Scores on different tasks by the same person may refer to different work. You can inspect these links before fitting. If a selected rater has missing essay or recording IDs, the list includes only confirmed matches.

Check which criteria each panel scored. Suppose both panels scored all 48 people, but panel A scored only criteria 1 and 2 and panel B only criteria 3 and 4. Without other links or anchors, ordinary JML cannot separate panel severity from criterion difficulty. The contrast and its interval are blank. A blank estimate does not mean equal severity.

For calibration against known external logit locations, enable **Fix known facet locations or abilities (anchors)**. Paste the header and data from a tab-separated table such as the illustrative values below.

~~~text
Facet	Level	Anchor
Rater	R01	0.25
Criterion	Content	-0.4
~~~

For the generated wide-format criterion, use its original name `Criterion` (or `Criterion.1`, etc., if already in use) in anchor and reference-plan input. Use the facet names in the facet measures table and IDs from the current data. Match the reference calibration's origin, direction and scoring rules. The fixed locations appear in the results and in the generated R script. Standard errors of the remaining estimates are conditional on those values. To prepare a reference table in R, run `a <- mfrmr::make_anchor_table(fit, facets = "Rater")` on an inference-ready reference fit and select shared levels. For a known ability, select ordinary JML with RSM or PCM. Enter the column assigned to **Person ID** under Facet, the benchmark ID under Level and its logit value under Anchor. For example, if `Script` is the Person ID column, the row `Script    E03    -0.5` (separated by tabs) fixes script E03 at −0.5 logits. Use a globally unique script ID for a separate ability per script. With student ID assigned to Person ID, the value applies to all that student's ratings, even across essays or recordings. The essay or recording ID tracks which work was shared. If the person ID already identifies a globally unique essay or recording, select **Use the person ID as the essay or recording ID** to count shared work using that column. Group means and category thresholds are outside this option.

The person table marks fixed values and leaves their model SE blank. Even an all-minimum or all-maximum benchmark contributes its ratings at its supplied ability. Estimates and intervals for the other parameters condition on the reference values. In **Advanced panel comparison**, select **Release each fixed ability in turn** to compare the A minus B contrast with all benchmarks fixed and after releasing each one. Change is the refitted contrast minus the original, in logits. Read the status for each row, especially after the last benchmark is released. Each row has its own conditional interval. A sole benchmark whose ratings are all at one endpoint can leave the calibration without a finite solution. When the model summary calls for review, the fixed reference table still records the supplied values.

## Choosing a measurement model

RSM shares category thresholds across criteria. Choose PCM when, for example, the transition from 1 to 2 may differ between Content and Language. GMFRM also estimates each criterion's discrimination by MML. A larger discrimination means that the odds of the higher adjacent category rise more rapidly with ability. Criterion discriminations have geometric mean one; a criterion's location describes its difficulty.

For a wide sheet, each score column identifies a criterion. For long data, assign the criterion column to **Other facets** and select it under **Criterion for model parameters**. Specify the full rubric range if an endpoint was unobserved. Select a criterion to display its thresholds and curves, or leave the selection blank to show all criteria. The calibration uses the same ratings in either case. Read threshold reversals within a criterion and compare its category curves on the horizontal logit scale relative to its location. If inference is withheld, check the listed reasons and the unused categories for each criterion.

On the category probability curves, bold segments identify the most probable score at each plotted location. Vertical dotted lines mark thresholds where adjacent scores are equally probable. With disordered thresholds, a score may never be the most probable.

## Which ratings entered the analysis?

Compare **Rating cells** and **Used ratings** in *Scoring sheet*. A zero within the rubric range is a valid rating. A blank is a missing rating and is omitted. Trace omissions to their input rows in *Ratings to review*. An allowed category can have zero observations. If a rubric endpoint was never observed, enter the endpoints under *Specify possible rating range*.

Check **Scoring sheet** for included and omitted ratings and **Model summary** for estimation status. Requested panel comparisons and person fair averages appear before the severity plot.

Expand **Rating rows and rater overlap** to find flagged input rows, work scored by more than one rater and the first 12 ratings. For long data, select **Show rating rows and rater overlap**. The section opens automatically when inspecting assignments alone.

Expand **Facet measures, separation and thresholds** for rater and task estimates, standard errors, fit and category thresholds. This section opens automatically for disordered common thresholds and for models with criterion-specific thresholds.

**Person score details** shows EAP and posterior SD under MML, or the person measure and model SE under JML, along with person fit. When **Person fair averages** is selected, its table gives rating counts, observed means and Fair(M) for each person.

The model summary and count tables identify how the endpoints were set. Suppose the rubric is 1–5, all retained ratings are between 1 and 4, and one person received only 4s. With the automatic range, ordinary JML uses 1–4 and marks a freely estimated person with all 4s as an extreme scorer. Their measure is blank. If you specify 1–5, the same person has an interior score. In an unanchored RSM, the unused 5 prevents estimation of the full set of common thresholds. JASP shows the transitions through 4 to 5, with blank estimates and standard errors, and withholds person measures for this calibration.

## How much work did two raters share?

Select **Rater overlap heatmap**. Switch between **Shared essays or recordings** and **Shared persons**. You can also use it with **Inspect assignments without fitting the model**. In the writing example R01 and R02 rated four of the same people. They both scored just one of the same essays, E03. Check the table of shared work to find the IDs.

A dash marks the same rater. Zero means no direct overlap. A question mark means a missing essay or recording ID makes the count unknown. On large maps, a cross marks unknown counts. Indirect links through other raters may still exist.

## Where is measurement most precise?

Select **Plots → Measurement precision by ability**. At each ability, lower conditional standard error (SE) means greater precision. Switch to **Test information** to see where ratings provide the most information. Set **Reference ability** to place the dotted line and compare both values in the table.

The default counts each distinct observed combination once. To compare plans, paste one tab-separated table per plan under **Specify one or two rating plans**. Include all model facets and **Count**, the positive whole number of ratings per person for each combination. Use calibrated levels only. For a wide scoring sheet use the generated criterion column name, usually **Criterion**. Combine repeated rows and leave plan B blank for one plan. Relative weights for fair averages are separate.

For example, one rater scoring two criteria calls for these columns.

\`\`\`text
Rater	Criterion	Count
R01	Content	1
R01	Language	1
\`\`\`

The calculation fixes the calibration and assumes conditional independence. It describes the planned ratings at a given ability. A person's posterior SD and the D-study SEM answer different questions.

## Are strict raters also less consistent?

Select **Plots → Pathway map**. Higher points indicate stricter raters. Choose Infit or Outfit on the horizontal axis. The vertical line marks the expected mean square of 1. A point to its right shows more variation than predicted. The horizontal line marks zero logits. A strict rater can still fit the model well.

The map follows the fit statistic in the measure tables. Vertical intervals extend 1.96 standard errors on either side of the measure. The pathway calculation uses the fit-adjusted standard error when available and otherwise the model standard error. Open diamonds denote fixed locations. Where counts vary, colour shows the count in the facet table.

## Which ratings were unexpected for a person?

Select **Plots → Residual heatmap by person**. Positive Pearson residuals mean a higher rating than expected, negative ones a lower rating. Each cell shows the largest absolute residual with its original sign. For ties the first retained rating is used. The table identifies the input row, the criterion, the observed and expected rating, and how many finite residuals were available. Compare the same work and criterion before attributing a difference to raters.

An asterisk marks an absolute residual of at least 2 before rounding. Use **Unexpected ratings** for the full list. The person filter retains all cells for people with at least one such rating. A dash denotes no retained rating and a question mark denotes ratings without a finite residual. The residuals use fitted person measures even when the fit table uses posterior values.

A page shows up to 20 people and 10 levels. Pages move across columns first, then down to the next people. To group both maps by criterion, select **Use criteria for the pathway and residual maps**. Long sheets require a criterion in Other facets. Wide sheets use the criterion score columns.

## Which ratings should I check?

Select **Plots → Rater fit: infit and outfit**. Each point represents a rater. Infit gives more weight to informative ratings. Outfit is more sensitive to unexpected ratings far from a person's estimated ability. Both axes show mean squares with an expected value of 1. A higher value suggests more variation than predicted. Check the original ratings and assignments before drawing conclusions. The lines do not define pass or fail.

The plot follows the fit statistic in **Facet measures**. MML uses posterior values by default. JML always uses plug-in values. Where counts differ, colour shows the rating count from that table. For JML, check the model summary for exclusions from calibration or fit diagnostics. Points can overlap. All rater IDs and values are in the table.

## Which scores did each rater use?

Select **Rating diagnostics → Category use by rater**. Each row pools the rater's complete ratings across tasks and criteria, including minimum and maximum scores. Switch between percentages and counts. A zero means that category went unused. Set the full rubric range to include unobserved endpoints. If the range spans more than 20 categories, only observed categories are shown. Use the counts table if more than 20 were observed.

This descriptive plot also works before fitting a model. A difference in category use can reflect the work assigned to each rater. Consult the severity estimates before interpreting such a difference as a rater effect.

## Explore a figure

In JASP 0.99, open a supported figure's menu and choose **Interactive plot** if available. Hover for values and use the zoom tools to inspect a region. Switch back to the static figure to check the original layout. The bias heatmap uses purple for more lenient scoring and teal for stricter scoring. Use the signed values and the table to interpret it.

## Interpreting the Wright map

Select **Wright map** under **Plots**. Higher positions correspond to greater ability, difficulty or severity.

The bars on the left count persons in each ability interval. Read person, rater, task and criterion locations against the same vertical logit axis. In the step column, each label identifies two adjacent categories. Its point marks the threshold relative to the element location; PCM and GMFRM label each step with its criterion. The fair-average scale on the right gives the expected rating at each ability with the facets at their calibration means.

Open diamonds at the edge of the histogram show distinct fixed abilities. Each person with a finite ability, including each fixed person, contributes once to the bars. The caption counts fixed persons and reports any persons omitted because they have no finite measure. For PCM and GMFRM the fair-average axis uses the criterion mix pooled across ratings. A person scored on a different mix can have a different Fair(M).

## Did the raters score the same work?

Use **Essay or recording ID** for the column that identifies one response within a person. In the writing example, two raters who read essay E03 both use E03. Another essay by the same writer has its own ID. In the speaking example, use the recording number. Older sheets may call this column `Performance`. Compare *Shared persons* with *Shared essays or recordings* in *Rater overlap*. Find the IDs in *Essays or recordings scored by multiple raters*. If either rater is missing an ID, the shared count is unknown. Zero means the raters scored different work. Links through other persons or facets may still support a model comparison.

## How severe is each rater?

Assign **Rater ID** to display **Plots → Rater severity (forest plot)**. Each point is the rater’s estimate from the facet measures table. The right margin gives the rating count (n), estimate and interval limits. Points farther right indicate greater severity. The dashed line marks zero on the calibration scale. Horizontal lines are individual 95% Wald intervals, calculated as the estimate ± 1.96 model SEs. Raters are ordered from most to least severe. Each plot contains up to 25 raters and uses the same horizontal scale. An open diamond identifies a rater fixed at a reference value. Its position is known under the calibration and has no estimated interval.

To estimate a particular difference, use **Advanced panel comparison**. Its interval uses the covariance of the rater estimates. Overlap between two individual intervals does not test their difference.

## How do two prespecified panels compare?

*Rater severity contrast (A minus B)* subtracts B's mean severity from A's, weighting raters equally within each panel. **A positive estimate points to greater severity in A**, hence a lower expected rating under otherwise identical conditions. Read the number of essays or recordings scored by both panels, 95% interval and inference status together. Few shared essays or recordings give limited direct evidence. “Estimate available” describes the calculation. An interval containing zero leaves the direction uncertain and cannot establish equivalence. If inference is withheld, read the reason before drawing a conclusion.

## Why are there three scores for one person?

Under **Adjusted scores**, select **Person fair averages** and **Compare scores for one person**. Pick an ID or leave it blank for the first person in the table. To see the third point, also select **Score everyone on a common rating plan**.

The circle, diamond and square use the same rating scale. A change in the expected rating reflects a change in scoring conditions. It does not show that the person's ability changed. A fixed ability has no estimated interval. If a plan is invalid, the plot keeps the first two rows and the table explains the problem.

- **Observed mean** averages the usable ratings the person actually received.
- **Fair(M)** is the model-expected rating at that person's measure with the facets at their mean locations.
- **Common-plan mean** is the expected rating under the same weighted combinations of raters, tasks and criteria for everyone. The *Common rating plan* table lists those combinations and weights.

All three use the original rating scale. The conditional 95% bounds transform uncertainty about the person's ability into an interval for the **common-plan expected rating**, keeping calibration and plan weights fixed. MML uses a normal approximation based on the EAP and posterior SD. JML uses the person measure and its model SE. They exclude calibration uncertainty and the variation of individual future ratings.

## What should I revisit in the residual plot?

First-component loadings can suggest criteria whose ratings move together after accounting for the model. Their signs can be reversed together. Revisit the original ratings for those criteria. If a group has no plot, match the number beside *Withheld* to the table note. A residual pattern alone cannot establish a halo effect or differential facet functioning.

## How should I report rater fit and separation?

The facet measures table puts severity, model SE, number of ratings, observed mean and Fair(M) alongside infit and outfit mean squares. Under the model, mean squares near 1 indicate the expected residual variation. Infit gives more weight to informative ratings. Outfit is sensitive to unexpected ratings far from the person's expected score. MML integrates over the person posterior by default. JML always uses plug-in fit. Choose **Plug-in mean squares (Table 7 style)** to evaluate fit at the fitted person scores. Report the method and the version from the model summary.

**Separation and reliability** summarizes each facet. For raters, separation is the estimated SD of severity after correction for measurement error divided by the root mean squared SE. Reliability is the corrected variance divided by observed variance. A high value means that raters' severities are distinguishable. The Real columns use fit-inflated SEs. Person EAP separation uses the variance of EAPs and mean posterior variance. For JML persons the variance of finite measures is corrected for mean squared model SE. An undefined index is left blank.

## Which ratings and categories warrant a second look?

**Unexpected ratings** lists ratings with absolute Pearson residual at least 2. A positive residual means the observed rating exceeded the expected rating. Use the input row and IDs to find the original work. **Use of rating categories** includes all declared categories within each criterion for wide data or each facet level for long data. Counts use retained ratings, and the mean counts the finite person measure once per rating. A threshold reversal means the next estimated step lies below the preceding one. Consider the counts, uncertainty and rubric descriptors together.

## Is a rater especially severe on one criterion?

Select **Rating diagnostics → Rater-by-criterion bias (FACETS Table 13)** and assign a **Rater ID**. With one score column per criterion, the column names identify the criteria. With one rating column, assign the criterion ID to **Other facets**, then select that column under the bias option. The table uses the current MML or JML fit.

**Distinct person IDs** counts each ID once per rater and criterion among the usable ratings. For example, six ratings from three people on two tasks give three IDs. A repeated ID is a reason to check the scoring design. The table does not test for a halo effect or a difference in severity between groups of people (DFF). Holm adjustment includes only combinations with a test result. It does not account for dependence between ratings.

Each row asks whether one rater scored one criterion differently from what the person's ability, the rater's overall severity and the other fitted facets predict. Compare the following columns when reading a FACETS report alongside JASP.

| FACETS Table 13 | JASP | How to read the row |
| --- | --- | --- |
| Observed Count | Usable ratings | Number of ratings for this rater on this criterion. |
| Obs-Exp Average | Observed minus expected (points) | A negative value means the average rating fell below expectation on the original rubric. |
| Bias Size | Extra severity (logits) | Positive means stricter and negative means more lenient. To compare signs, check the FACETS setting. `Bias = Difficulty` uses the same direction and `Bias = Ability` uses the reverse. |
| Model S.E., t, d.f., Prob. | Conditional SE, t, df, Unadjusted p | The test asks whether the local shift is zero with the calibration held fixed. Use the separate Holm-adjusted p column when screening all tested combinations together. |

In the JML writing example, find **R01 × Language**. The five ratings average **1.20 points** against an expected **1.57**. The difference of **−0.37 points** and the shift of **+1.71 logits** both indicate stricter scoring on Language than predicted. The conditional SE is 1.01, the unadjusted p is .165, and the Holm-adjusted p across nine combinations is 1.00. These five ratings are worth rereading against the Language descriptors. They provide limited evidence for a systematic shift. [FACETS Table 13](https://winsteps.com/facetman64/table13.htm) · [FACETS bias direction](https://www.winsteps.com/facetman64/biasdirection.htm)

This comparison needs usable ratings from at least two raters and two criteria. Only cells with usable ratings appear. For a cell consisting entirely of minimum or maximum ratings, the engine adjusts the local total by 0.3 points towards the interior and the row is marked. A single usable rating leaves the cell's p value blank. If calibration is withheld, the table explains the reason.

### How do two raters differ on the same criterion?

Under **Rater-by-criterion bias**, try the JML writing example.

1. Select **Heatmap of extra severity**. On Language, R01 scored more strictly than expected (+1.71 logits) and R02 more leniently (−2.38). Colour shows the size and direction of the estimate. An asterisk marks a Holm-adjusted cell p value below .05 before rounding. A dagger (†) marks an estimate without a test. A dash means no estimate is available. Use Table 14 for pairwise differences.
2. Select **Compare extra severity (FACETS Table 14) → Raters within each criterion**. For Language, R01 minus R02 is **+4.10 logits**. The unadjusted p is .037. After Holm adjustment across the nine comparisons, p is .329. The difference merits a closer look, but the evidence for a systematic difference is limited.
3. Select **Inspect ratings for one combination** and choose **R01** and **Language**. Use the input row and essay ID to find the five ratings. Compare each score with its expected value before the local adjustment.

To compare two criteria for one rater, choose **Criteria within each rater**. In either direction the contrast is A minus B. The RajuSA-Welch test treats the fitted measures as fixed. Holm adjustment covers all available tests in the selected direction, separately from Table 13. A blank p means the test was unavailable. For comparison with FACETS, match the JML model, rating range and extreme score settings.

## Which scores differ on the same work?

Choose **Rating diagnostics → Compare ratings of the same work**. Start with the essay or recording ID. For wide data, pick a criterion column. For long data, add the criterion to **Other facets**, then select its column and value. Blank filters include all matches. You can also use this comparison while inspecting assignments.

Read across one row to compare the original scores. The person, essay or recording and every other assigned facet must match. For example, on E07 the two raters gave 2 and 3 for Content, but both gave 2 for Organization. A dash indicates no usable rating. Zero is a rating. Use the match number to find the input rows.

A match counts once even if three or more raters scored it. If any scores differ, it counts as a disagreement. The count covers the selection before **Only show disagreements** and pagination. The exact agreement table below counts pairs. A single difference cannot establish a rater's general severity.

Only complete scores with known IDs can be compared. If a rater appears twice on a match, the entire match is excluded. Check for duplicate entries or include the rating occasion as a facet. Each page has up to 12 matches. If more than 12 raters appear, narrow the selection or use the table.

In training, two raters might give (2, 1, 2) and (2, 2, 1) for the same recording. Both totals are five, but the second and third criteria differ. If the benchmark is (3, 2, 2), both raters also score the first criterion below the benchmark. Show all matches when checking the benchmark.

## How often did two raters agree on the same work?

Give the same essay or recording the same ID across raters. Two ratings form a pair when the person, the essay or recording, and all other model facets including the criterion match. Records with missing unit IDs are excluded. Duplicate scores by one rater on one unit require an occasion identifier or correction. Both proportions use the same pairs. The expected exact agreement sums the products of the two raters' fitted category probabilities.

When panels rate different cohorts, differences in proficiency can resemble rater severity. Shared essays directly link the panels. Read their number, content and representativeness alongside the interval. A shared person who submitted different essays supplies a different kind of link. MML assumes a common person population. Ordinary JML uses the observed assignments and any supplied reference values. Its panel table counts shared people who contribute to calibration, including fixed benchmarks with extreme totals.

## How do I use a score in another analysis?

Under **Save person scores to the data**, enter a new column name for the person measure (EAP under MML or the finite JML estimate, in logits), Fair(M) (rubric points), or both. Scores follow the person ID in each original row. People without a usable estimate receive missing values. If a change to the input prevents scoring, the score columns are cleared. Correct the input to recalculate them. Use one record per person for a person-level correlation or regression; repeated score rows would give more weight to people with more ratings.

## From FACETS to JASP

Open your ratings as a long or criterion-wide scoring sheet and assign the columns. **Facet measures** brings together measures in logits, model SE, rating counts, observed means, Fair(M), infit and outfit. **Plots → Wright map** places persons and facets on a common scale. The module reads the scoring data through JASP. It has no importer for a FACETS control file.

For a Table 7 comparison, select **Calibration method → Joint maximum likelihood (JML)**. The verified comparison used common thresholds (RSM), no anchors and plug-in infit and outfit. A person with only minimum or only maximum ratings has no finite unadjusted JML estimate. Their ratings count in the scoring sheet and contribute to calibration only if their ability is fixed. The model summary reports the calibration count. When fewer ratings enter infit and outfit, it also reports that count. Ratings with negligible model variance can still contribute to calibration. Match rating rows, scale origin, directions, category bounds, anchors and extreme-score handling when comparing with FACETS. The default MML estimates person EAPs. Choosing plug-in fit under MML keeps that calibration.

**Rater severity contrast** compares overall severity, averaged across the raters in each panel. **Rater-by-criterion bias** gives local cell estimates corresponding to FACETS Table 13. Select Table 14 for local comparisons. Joint estimation of interactions is available in the mfrmr R package. The pinned engine supports MML, JML and CML for RSM and PCM. GMFRM additionally estimates discrimination and supports MML and ordinary JML. [Estimation in mfrmr](https://github.com/Ryuya-dot-com/mfrmr/blob/7104f719592d115bc33f86a2175515802ad75ee1/man/fit_mfrm.Rd) · [Two-facet bias analysis](https://github.com/Ryuya-dot-com/mfrmr/blob/7104f719592d115bc33f86a2175515802ad75ee1/man/estimate_bias.Rd)

## Run the calibration in R

Select **Show R script** to see the original column names, model, estimator and any declared rating range at the end of the results. Copy the code into R with the mfrmr revision in this module’s lockfile installed. Choose a UTF-8 CSV containing the rows used by JASP, or replace the opening CSV assignment with `sheet <- your_data`. Inspect `fit$readiness` first. The category thresholds are in `fit$steps` and the GMFRM criterion discriminations are in `fit$slopes`. Uncomment the plot calls for a Wright map or category probability curves. In JASP, the forest plot compares rater severities and their individual intervals. The residual loading plot shows patterns of unexplained variation.

## References

For an introduction to distinguishing rater severity from other rater effects, see Myford and Wolfe (2003). [Detecting and measuring rater effects using many-facet Rasch measurement, Part I](https://pubmed.ncbi.nlm.nih.gov/14523257/)

The JASP results include software citations for the application, module and estimation engine, with the versions used for this analysis.

## Reading the saved examples

Opening a starter example calculates its tables and plots in the current JASP language. Column names, criterion names and essay or recording IDs retain their spelling from the scoring sheet.

**Which essays were scored by the same raters?.** Did the raters read the same essays? The scoring sheet uses 44 of 45 rating cells. The missing Organization score is on input row 7. Each pair of raters scored four of the same writers and one of the same essays.

**Comparing two rater panels.** Is R01 more severe than R02 and R03 on average? The estimated difference is +1.25 logits. The 95% interval (−0.15 to 2.65) includes zero. Five writers appear in both panels, but only two essays link the panels directly.

**Rater severity and agreement.** Do the raters differ in severity, and do they give identical scores? The model reliability for rater severity is 0.677. Exact agreement was one of nine paired ratings, compared with a model expectation of 48.3%. These statistics answer different questions.

**Writing scores under ordinary JML.** Ordinary JML calibrates the same 44 writing ratings as the MML example. For writer P01 the JML measure is −2.44 logits (model SE 0.87). R01 is 1.53 logits more severe than the average of R02 and R03; the 95% interval includes zero.

**Criterion-specific rater bias.** R01 gave five Language ratings. Their observed mean is 0.37 rubric points below the additive expectation. The local estimate is +1.71 logits of extra severity. All nine Holm-adjusted p values are 1.00. Use the original work and descriptors to investigate the pattern.

**Comparing 100 raters.** Each of 100 raters scored 12 people on two criteria. The four forest plots show all 100 severity estimates and their individual 95% intervals on the same logit scale. Each rater contributed 24 ratings.

**Fixing two reference abilities.** Two illustrative reference abilities, P02 = −0.5 and P04 = 1 logit, are fixed for ordinary JML. Each release row compares panel A with panel B after freeing one of these two values.
