# jaspMfrmr visualization gallery

[User guide](../README.md) · [日本語版](README.ja.md)

Select a plot to view it at full size. Download the linked .jasp file and open it in JASP to inspect the data and settings.

These examples use the development module with mfrmr 0.4.3. In JASP 0.99, choose **Interactive plot** from the figure menu when available to inspect values and zoom in.

[Wright map](#wright-map) · [Rater severity](#rater-severity) · [Rater overlap](#rater-overlap) · [Rater fit](#rater-fit) · [Category use by rater](#category-use-by-rater) · [Pathway map](#pathway-map) · [Residual heatmap by person](#residual-heatmap-by-person) · [Scores for one person](#scores-for-one-person) · [Ratings of the same work](#ratings-of-the-same-work) · [Measurement precision](#measurement-precision) · [Extra severity](#extra-severity) · [Category probability curves](#category-probability-curves) · [Residual PCA](#residual-pca) · [G-study variance components](#g-study-variance-components) · [D-study plan comparison](#d-study-plan-comparison)

## Wright map

**Who scores most strictly?**

[![Six writers and three raters share a logit scale. R01 is highest in the Rater column.](wright-map.png)](wright-map.png)

Higher positions in the **Rater** column indicate stricter scoring. R01 has the highest estimated severity (+0.83 logits), followed by R03 (−0.02) and R02 (−0.81). The purple bars count writers in each ability interval. The right edge gives the expected rating at average facet locations.

**Plots → Wright map** · [Writing example (.jasp)](../inst/examples/rubric-wide.jasp)

## Rater severity

**How precise are the severity estimates?**

[![Three dots show rater severity. Each individual 95% interval crosses the dashed zero line.](rater-severity.png)](rater-severity.png)

A point farther right indicates greater severity. Each line is an individual 95% interval. The right margin gives the rating count, severity estimate and interval for each rater. All three include zero. To assess a specific difference between raters, use the panel comparison and check the interval for the difference.

**Plots → Rater severity (forest plot)** · [Writing example (.jasp)](../inst/examples/rubric-wide.jasp) · [100-rater example](../inst/examples/rater-severity-100.jasp)

## Rater overlap

**How many essays did R01 and R02 both score?**

[![Each pair scored one essay in common.](overlap.png)](overlap.png)

R01 and R02 scored four of the same people. They scored one of the same essays, **E03**. Switch the unit to compare shared persons. A zero means no direct overlap and a question mark means the count is unknown.

**Rater overlap heatmap** · [Writing example (.jasp)](rubric-overlap.jasp)

## Rater fit

**Whose ratings varied more than the model predicted?**

[![R03 has the largest infit and outfit mean squares of the three raters.](rater-fit.png)](rater-fit.png)

In this JML example, **R03** has an infit of 1.22 and an outfit of 1.29. Both exceed the expected value of 1. R03 contributed 14 ratings. Review the original ratings before drawing conclusions. Use the lines as guides.

**Plots → Rater fit: infit and outfit** · [Writing example (.jasp)](rubric-rater-diagnostics.jasp)

## Category use by rater

**How often did each rater give a score of 2?**

[![R03 used category 2 for 8 of 14 ratings. R01 used it for 7 of 15.](rater-categories.png)](rater-categories.png)

**R03** gave a 2 on 8 of 14 ratings (57.1%). R01 gave a 2 on 7 of 15 (46.7%). Each row uses that rater's own total. Switch to counts to check the numbers. Different assignments can affect these percentages.

**Rating diagnostics → Category use by rater** · [Writing example (.jasp)](rubric-rater-diagnostics.jasp)

## Pathway map

**Does the strictest rater also have the most variable ratings relative to the model?**

[![R01 is highest on the severity axis. R03 is farthest right on the infit axis.](pathway.png)](pathway.png)

In this JML example, **R01** is the strictest (+1.02 logits). **R03** has the highest infit (1.22). Higher points mean stricter scoring. Points to the right of 1 indicate more variation than expected. Use these guides to decide which ratings to review.

**Plots → Pathway map** · [Writing example (.jasp)](rubric-diagnostic-maps.jasp)

## Residual heatmap by person

**Which ratings for P04 are worth a closer look?**

[![For P04, the selected residuals include +2.20 for R03 and −2.15 for R01.](residual-map.png)](residual-map.png)

Each cell shows the largest residual in absolute value, with its sign. For essay **E07**, R03 scored Content higher than expected (+2.20, row 8) and R01 scored Language lower (−2.15, row 9). These are different criteria. Check the original ratings in the table below the map. An asterisk marks an absolute residual of at least 2 before rounding.

**Plots → Residual heatmap by person** · [Writing example (.jasp)](rubric-diagnostic-maps.jasp)

## Scores for one person

**Why does P01 have three scores?**

[![P01 has an observed mean of 1.00, Fair(M) of 1.11 and a common-plan mean of 1.32. Only the square has an interval.](person-scores.png)](person-scores.png)

**P01** received an average of 1.00. The model predicts 1.11 at average facet locations (Fair(M)) and 1.32 under the same scoring plan used for everyone. The horizontal line shows the conditional 95% interval for the last value (0.96 to 1.70). The person is the same in all three rows. The scoring conditions differ.

Choose **Adjusted scores → Person fair averages → Compare scores for one person** and select an ID. In the [writing example (.jasp)](rubric-person-scores.jasp), the common plan assigns 25% of the weight to R01 scoring Content on Essay A and 75% to R02 scoring Language on Essay B. The interval holds the plan and calibration fixed.

## Ratings of the same work

**On which criteria did R01 and R03 disagree for essay E07?**

[![For E07, R01 gave 2, 2 and 1. R03 gave 3, 2 and 2. They agreed on Organization.](matched-work.png)](matched-work.png)

On **E07**, R01 and R03 gave different scores for Content (2 and 3) and Language (1 and 2). Both gave 2 for Organization. Compare scores across one row. A dash means no usable rating. Check rows 9 and 8 of the input sheet before drawing conclusions about severity.

**Rating diagnostics → Compare ratings of the same work** · [Writing example (.jasp)](rubric-matched-work.jasp)

Select an essay and a criterion, or leave the filters blank to see all nine matches. Choose **Only show disagreements** to focus on the eight rows with different scores. These filters leave the exact agreement table unchanged.

## Measurement precision

**How much precision would two more raters add?**

[![At zero logits, the plan with sixteen ratings has a smaller conditional standard error than the plan with eight.](precision.png)](precision.png)

Each rater scores four criteria. At an ability of 0 logits, conditional SE is **0.429** for two raters and **0.303** for four. The calculation holds the calibration fixed and assumes conditionally independent ratings.

**Plots → Measurement precision by ability** · [Two plans and a reference ability (.jasp)](precision-plans.jasp)

## Extra severity

**Do raters score Language more strictly than expected?**

[![On Language, R01 is 1.71 logits stricter and R02 is 2.38 logits more lenient than expected.](bias-heatmap.png)](bias-heatmap.png)

Teal shows stricter scoring and purple shows more lenient scoring. An asterisk marks a cell with Holm-adjusted p < .05, a dagger marks an unavailable test and a dash marks a missing estimate. The **Language** difference between R01 and R02 is +4.10 logits. In Table 14 the unadjusted p is .037 and the Holm-adjusted p is .329. Check the five ratings from R01 against the rubric before drawing conclusions.

**Rating diagnostics → Rater-by-criterion bias → Heatmap of extra severity** · [Writing example with comparisons (.jasp)](rubric-bias-comparisons.jasp)

## Category probability curves

**Which score is most likely?**

[![Four curves for ratings 1 to 4. Categories 2 and 3 peak in the middle of the scale.](category-curves.png)](category-curves.png)

Bold segments identify the most probable score. Vertical dotted lines mark the thresholds between adjacent scores. In this example with 48 people and 768 ratings, category 3 is slightly more likely than category 2 at zero logits. The two curves cross near −0.06 logits, where the two scores are equally likely.

**Plots → Category probability curves** · [Four-category example (.jasp)](../inst/examples/many-facet-rating-scale.jasp)

## Residual PCA

**Which criteria show different residual patterns?**

[![Content and Language load on opposite sides of the first residual component. Organization is closer to zero.](residual-pca.png)](residual-pca.png)

Content and Language lie on opposite sides of zero. Revisit essays where the two ratings depart from their model expectations in opposite directions. The signs can reverse together. Each pair of criteria shares just six writers, and the first eigenvalue is 1.710.

**Plots → Residual PCA (first contrast)** · [Residual analysis (.jasp)](../inst/examples/rubric-residual-pca.jasp)

## G-study variance components

**Where does score variation come from?**

[![Person differences account for 45.9% of variance, raters for 20.4% and tasks for 7.8%.](g-study.png)](g-study.png)

Differences between people account for **45.9%** of the composite score variance in this study. Raters account for **20.4%** and tasks for **7.8%**. The remaining rows show interactions and residual variation. The D-study uses these estimates to compare scoring plans.

Select **Plots → G-study variance components** and expand **G-study: observed assignment and variance components**. · [Scoring plan example (.jasp)](../inst/examples/rubric-planning.jasp)

## D-study plan comparison

**A second rater or a second task?**

[![Plans A and B have the same G coefficient. Plan A has a higher Phi coefficient.](d-study.png)](d-study.png)

Both plans require two readings per person. **Plan A** assigns two raters to one task. **Plan B** assigns one rater to two tasks. The projected G for relative decisions is 0.788 for both. For absolute decisions, Φ is 0.597 for A and 0.552 for B. The dashed line marks 0.80 for illustration. Change it under **Reference coefficient**.

**Plots → D-study plan comparison** · [Scoring plan example (.jasp)](planning-guide.jasp)

---

[Back to the user guide](../README.md) · [Rating model help](../inst/help/ratingScale.md) · [Scoring plan help](../inst/help/generalizability.md)
