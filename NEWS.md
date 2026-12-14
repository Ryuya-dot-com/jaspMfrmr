# jaspMfrmr 0.2.0

## Results, scoring diagnostics and compatibility

* The scoring sheet, model status and requested comparisons precede the default maps. D-study plans precede the weights and G-study estimates. Expand the relevant heading to inspect individual scores, rating rows, model diagnostics or variance components.
* For code that inspects the JASP results tree, rating rows and overlap now belong to `inputDetails`, facet tables to `modelDetails` and observed G-study results to `gDetails`. The R function arguments and scoring calculations are unchanged.

* The severity plot lists rating counts, estimates and individual intervals beside each rater. The heatmap distinguishes Holm-adjusted cell tests, unavailable tests and missing estimates.
* The Wright map states the direction of the scale. Category curves highlight the most probable score. D-study plots identify different allocations with the same number of readings per person.
* The Japanese interface and help use 一般化可能性理論 for the theory and G-Study and D-Study for the analyses. All 15 plots in the Japanese gallery link to examples that recalculate in the current JASP language.

* The module uses mfrmr 0.4.3. Reopen a copy of a 0.1.0 analysis to review the updated results and software citations before saving it.
* Both R functions retain the positional arguments and defaults of the catalog release 0.1.0. In ratingScale(), the fourth argument is commonPlan. Users of interim builds should name options such as categoryUse explicitly. Regenerating them checks the public signatures and preserves the complete R help for both analyses.

* Trace repeated ratings and missing work IDs to the input rows. Check missing submissions against the roster and review same-work scores by criterion.
* Check whether a panel interval includes zero, how many contrasts enter the Holm adjustment and why a residual PCA was withheld.
* Review pasted weights, the composite scale and the number of distinct raters for each scoring plan. The plan plot uses a single legend for line colour and pattern.

* Compare ratings of the same essay or recording across raters. Filter by person, work or criterion and trace disagreements to their input rows before fitting a model.

* Compare one person's observed mean, Fair(M) and common-plan mean on the original rating scale. Only the common-plan mean has a conditional interval.

* Compare severity or criterion difficulty with fit on a pathway map. Trace the largest signed Pearson residual in each heatmap cell back to its original rating.
* Compare rater infit and outfit against the model expectation of one. Inspect category counts or percentages by rater before or after fitting the model.
* Plots now use viridis colours, with a neutral midpoint for signed bias. The pinned JASP graph libraries support Plotly conversion and reference lines in JASP 0.99.
* Inspect shared work or shared persons before fitting a model. Compare conditional SE and information for two rating plans at a reference ability. D-study plots can display a reference coefficient.

* The module now uses the mfrmr 0.4.3 release from R-universe. The bundled analyses and gallery examples have been recalculated with this version.

* For ordinary JML, the model summary reports when the number of ratings used for fit diagnostics differs from the calibration count.

* Rater-by-criterion bias now includes a heatmap, pairwise comparisons (FACETS Table 14) and the input ratings for a selected combination. The default Table 13 output is unchanged.

* The forms and tables now identify the essay or recording being scored. The writing examples call the essay ID column `EssayID`. Previously saved analyses continue to use the column assigned in the original sheet.

* The model summary and count tables identify whether rating endpoints were inferred or specified. Ordinary JML marks extreme scores in the person table. When unused categories prevent common-threshold inference, the threshold table retains the rubric transitions and explains its blank estimates.

* Rating diagnostics can show observed score counts for each person and rater in either scoring-sheet layout, including during assignment inspection and when inference is withheld. The bilingual guides now start with reading the results in JASP.

* Wright maps mark fixed abilities and report omitted nonfinite measures. Forest plots distinguish fixed rater locations. D-study plots show rater counts on the horizontal axis when the task count is held fixed, and explain unavailable projections and variance percentages.

* Wide-sheet messages now point to original input rows. Long-format G-studies count rows with missing model IDs separately from identifiable scoring occasions. Missing numeric IDs and whitespace-only IDs are omitted consistently in the scoring-sheet audit and fitted analyses.
* Common plans accept facet names such as WeightGroup. Residual PCA axes follow the display language, and variance plots identify the additional components of absolute error.

* The default results follow the JASP display language, including the G-study variance plot and generated wide-format column labels. The eight example interpretations are available in each language’s help.
* A globally unique script or recording ID can identify both the person unit and the performance. The exported R code applies the same performance-ID cleanup and reports unavailable panel comparisons.

* Ordinary JML for RSM and PCM accepts known person or script abilities. Fixed abilities appear in the person table and can be released one at a time to examine their influence on a panel contrast.

## Earlier changes in the registration beta

* Assign a rater ID to display all rater severity estimates with individual 95% intervals, up to 25 raters per plot on a common axis. Prespecified A minus B contrasts are available under Advanced panel comparison. The planning analysis combines G-study estimates and D-study projections.

* Added optional rater-by-criterion local bias for wide and long data, with conditional SEs, cell counts, Holm-adjusted tests and a bilingual saved writing example.

* Choose ordinary JML for the common-threshold rating scale model. The JML writing example includes model SEs, plug-in fit, a Wright map and saved scores. Existing analyses open with MML and EAP.

* The module appears as **MFRM & G-theory** in English and **MFRM & 一般化可能性理論** in Japanese. Saved analyses keep the same module identifier.

* The scoring sheet leads the rating-scale results. Individual measures and the input preview open on demand. Missing and unassigned performance IDs now have separate explanations. Four saved examples include bilingual case notes, and both analyses cite the module and engine versions.

* Measure tables now include observed means, Fair(M) and posterior or plug-in infit/outfit. Separation and reliability use the same calibration.
* Added unexpected ratings, paired observed and expected exact agreement, category use and threshold reversal warnings. Person EAP and Fair(M) can be written to named data columns.
* The Wright map and category curves use the JASP display language. Japanese model warnings retain the affected row numbers, counts and identifiers.
* When an input error prevents scoring, saved EAP and Fair(M) columns are cleared and the results explain the reason in the display language for missing ratings.
* English and Japanese inference messages explain withheld results. The model summary records the engine version, model, estimator and person scoring method.

* Set the start, end and step for tasks and raters to project G and Phi for each requested design.

* The D-study plot shows projected G and Phi across task counts at each selected rater count, with plans A and B marked on the curves.
* When G-study estimation fails, the results start with the reason and instructions for inspecting the assignments.

* The earlier beta used mfrmr 0.4.1 from R-universe. Version 0.2.0 pins mfrmr 0.4.3 by SHA-256.
* The public source contains synthetic scoring examples. Facilitator and observer materials are kept separately.

# jaspMfrmr 0.1.0

## Original catalog release

* Added a many-facet rating scale analysis for long-format ratings, using the mfrmr 0.4.1 release archive bundled with the module source.
* Added criterion-wide scoring sheets, an input-row preview, counts of usable and missing ratings, and rater overlap by person and performance. Assignments can be inspected before calibration.
* Added person fair averages, common-plan expected ratings and conditional intervals, and rater or panel severity contrasts with direct overlap counts.
* Added residual PCA loading plots with pairwise overlap and availability reasons.
* Added G-study and D-study analyses for fixed rubric composites, with crossed or task-nested raters and two adjustable scoring plans.
* Added English and Japanese in-app help, a Japanese interface and results catalog, and distinct crossed and nested rater counts in D-study plans.
* Added a synthetic speaking sheet and saved analysis, participant tasks for both trial phases, and an observer recording sheet.
* Restored saved input formats, scoring plans, residual PCA groupings and rater assignments in JASP 0.99 using standard selection lists with the original option values.
