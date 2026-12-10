# jaspMfrmr 0.1.0

## Registration beta

* Assign a rater ID to display all rater severity estimates with individual 95% intervals, up to 25 raters per plot on a common axis. Prespecified A minus B contrasts are available under Advanced panel comparison. The planning analysis uses the name D-study in both languages.

* Added optional rater-by-criterion local bias for wide and long data, with conditional SEs, cell counts, Holm-adjusted tests and a bilingual saved writing example.

* Choose ordinary JML for the common-threshold rating scale model. The JML writing example includes model SEs, plug-in fit, a Wright map and saved scores. Existing analyses open with MML and EAP.

* The module appears as **MFRM & G-theory** in the English and Japanese ribbon. Saved analyses keep the same module identifier.

* The scoring sheet leads the rating-scale results. Individual measures and the input preview open on demand. Missing and unassigned performance IDs now have separate explanations. Four saved examples include bilingual case notes, and both analyses cite the module and engine versions.

* Measure tables now include observed means, Fair(M) and posterior or plug-in infit/outfit. Separation and reliability use the same calibration.
* Added unexpected ratings, paired observed and expected exact agreement, category use and threshold reversal warnings. Person EAP and Fair(M) can be written to named data columns.
* The Wright map and category curves use the JASP display language. Japanese model warnings retain the affected row numbers, counts and identifiers.
* When an input error prevents scoring, saved EAP and Fair(M) columns are cleared and the results explain the reason in the display language for missing ratings.
* English and Japanese inference messages explain withheld results. The model summary records the engine version, model, estimator and person scoring method.

* Set the start, end and step for tasks and raters to project G and Phi for each requested design.

* The D-study plot shows projected G and Phi across task counts at each selected rater count, with plans A and B marked on the curves.
* When G-study estimation fails, the results start with the reason and instructions for inspecting the assignments.

* Restore mfrmr from the GitHub release tag `v0.4.1`. The lockfile records the release commit.
* The public source contains synthetic scoring examples. Facilitator and observer materials are kept separately.

## Original catalog release

* Added a many-facet rating scale analysis for long-format ratings, using the mfrmr 0.4.1 release archive bundled with the module source.
* Added criterion-wide scoring sheets, an input-row preview, counts of usable and missing ratings, and rater overlap by person and performance. Assignments can be inspected before calibration.
* Added person fair averages, common-plan expected ratings and conditional intervals, and rater or panel severity contrasts with direct overlap counts.
* Added residual PCA loading plots with pairwise overlap and availability reasons.
* Added G-study and D-study analyses for fixed rubric composites, with crossed or task-nested raters and two adjustable scoring plans.
* Added English and Japanese in-app help, a Japanese interface and results catalog, and distinct crossed and nested rater counts in D-study plans.
* Added a synthetic speaking sheet and saved analysis, participant tasks for both trial phases, and an observer recording sheet.
* Restored saved input formats, scoring plans, residual PCA groupings and rater assignments in JASP 0.99 using standard selection lists with the original option values.
