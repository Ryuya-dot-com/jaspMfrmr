\name{ratingScale}
\alias{ratingScale}
\alias{ratingScaleInternal}
\title{Many-Facet Rating Scale Model}
\usage{
ratingScale(data = NULL, version = "1", categoryCurves = FALSE,
  commonPlan = FALSE, compareRaters = FALSE,
  criteria = list(types = list(), value = list()),
  facets = list(types = list(), value = list()), fairAverage = FALSE,
  inspectOnly = FALSE, layout = "long",
  panelA = list(types = list(), value = list()), panelB = list(types = list(), value = list()),
  pcaGrouping = "facet", person = list(types = list(), value = ""), planCells = "", planMode = "observed",
  plotHeight = 320, plotWidth = 480,
  rater = list(types = list(), value = ""), ratingMax = 4, ratingMin = 0,
  residualPca = FALSE, responseId = list(types = list(), value = ""),
  score = list(types = list(), value = ""), showAssignment = FALSE,
  specifyRange = FALSE, wrightMap = FALSE, categoryUse = FALSE,
  eapColumn = "", fairColumn = "", fitStatistic = "posterior",
  raterAgreement = FALSE, saveScores = FALSE, unexpectedRatings = FALSE,
  estimationMethod = "MML", jmlColumn = "",
  raterCriterionBias = FALSE, biasCriterion = "", raterForest = TRUE,
  measurementModel = "RSM", modelCriterion = "", shownCriterion = "", shownWideCriterion = "", useAnchors = FALSE, anchorCells = "", showPanelLinks = FALSE,
  showRScript = FALSE, benchmarkSensitivity = FALSE, personIsPerformance = FALSE, ratingCounts = FALSE,
  biasHeatmap = FALSE,
  biasContrasts = FALSE, biasDirection = "raters", biasRatings = FALSE,
  biasRaterLevel = "", biasCriterionLevel = "", biasWideLevel = "",
  overlapMap = FALSE, overlapUnit = "performances",
  precisionCurve = FALSE, precisionMetric = "se", precisionTheta = 0,
  precisionCustom = FALSE, precisionPlanA = "", precisionPlanB = "",
  raterFitPlot = FALSE, raterCategoryPlot = FALSE, raterCategoryUnit = "percent",
  pathwayMap = FALSE, pathwayStatistic = "infit", residualMap = FALSE,
  residualPage = 1, residualFlagged = FALSE, residualDetails = TRUE,
  mapsByCriterion = FALSE, mapCriterion = "", scoreComparison = FALSE, scorePerson = "",
  matchedWork = FALSE, workPerson = "", workResponse = "", workFacet = "",
  workLevel = "", workWideCriterion = "", workDifferences = FALSE, workPage = 1, ...)
}
\arguments{
  \item{overlapMap, overlapUnit}{Show pairwise counts of shared essays or recordings (\code{"performances"}) or shared persons (\code{"persons"}).}
  \item{precisionCurve, precisionMetric, precisionTheta}{Show conditional standard error (\code{"se"}) or test information (\code{"information"}) and both values at the reference ability in logits.}
  \item{precisionCustom, precisionPlanA, precisionPlanB}{Paste a tab-separated plan for one person with all calibrated facets and an integer Count column. A second plan is optional. By default each observed combination counts once.}
  \item{useAnchors, anchorCells}{Fix external facet locations or, with ordinary RSM or PCM JML, person or script abilities in logits. Paste a tab-separated table with Facet, Level and Anchor headers.}
  \item{personIsPerformance}{Use the person ID as the essay or recording ID when it identifies a globally unique script or recording.}
  \item{benchmarkSensitivity}{Refit the panel comparison after releasing each fixed person or script ability separately.}
  \item{showPanelLinks}{List observed person and essay or recording ID pairs rated by both selected panels, including when inspecting assignments only.}
  \item{showRScript}{Reproduce the calibration and inspect person measures, facet measures and thresholds in R.}
  \item{shownCriterion, shownWideCriterion}{Optionally select a criterion (a level for long data or a score column for wide data) for the threshold table and category curves. The calibration uses all assigned criteria.}
  \item{measurementModel, modelCriterion}{Select \code{"RSM"} for common thresholds, \code{"PCM"} for criterion-specific thresholds, or \code{"GMFRM"} for criterion-specific thresholds and discrimination (MML). For long data select the criterion from the other facets. Wide data use the rating column names.}
  \item{raterForest}{Display all calibrated raters on a shared logit axis with individual 95 percent Wald intervals using model SEs.}
  \item{raterCriterionBias, biasCriterion}{Show fixed-calibration local rater-by-criterion bias. Positive values indicate extra severity. The unadjusted p corresponds to Prob. in FACETS Table 13. The table also reports Holm-adjusted p values. For long data, select the criterion from the other fitted facets. Wide data use the criterion score columns.}
  \item{data}{Ratings with one score per row or one column per criterion.}
  \item{layout, criteria}{Use \code{"wide"} with one score column per criterion, or the default \code{"long"} with a single rating column.}
  \item{version}{JASP analysis syntax version.}
  \item{person, facets, score}{Person ID, other model facets and, for long-format data, the integer rating column.}
  \item{rater, responseId}{Optional rater facet and within-person essay or recording ID. Raters scoring the same response use the same ID.}
  \item{showAssignment, inspectOnly}{Show input rows and rater overlap. Wide input includes these details by default. Both layouts show the scoring counts. Inspection alone skips model fitting.}
  \item{matchedWork, workPerson, workResponse}{Compare observed scores from different raters on the same person, work and other facet levels. Optionally select a person or an essay or recording ID. Available in inspection mode.}
  \item{workFacet, workLevel, workWideCriterion}{For long data, filter by a column in Other facets and its value. For wide data, select a criterion column. Blank filters include all matches.}
  \item{workDifferences, workPage}{Optionally show only matches with differing scores. Each page contains up to 12 matches. A combination with repeated ratings by the same rater is excluded.}
  \item{scoreComparison, scorePerson}{With \code{fairAverage}, plot the observed mean and Fair(M) for a person ID. Leave the ID blank for the first retained person. With \code{commonPlan}, add its expected rating and the conditional 95\% interval when available.}
  \item{fairAverage, commonPlan}{Show observed means and Fair(M). Optionally score each person on the same plan and transform their conditional person-measure interval to the rating scale.}
  \item{planMode, planCells}{Use \code{"observed"} for equal weight per distinct observed facet combination or \code{"custom"} for tab-separated rows with facet names as headers and an optional positive Weight column.}
  \item{compareRaters, panelA, panelB}{Compare two disjoint sets of calibrated rater IDs. Each set receives equal weights within the set. Positive differences in logits indicate higher severity in A.}
  \item{estimationMethod}{Use \code{"MML"} (default) or ordinary \code{"JML"}. JML uses plug-in fit and omits all-minimum or all-maximum ratings of freely estimated persons from calibration. Ratings of persons with fixed abilities still contribute.}
  \item{pathwayMap, pathwayStatistic}{Plot rater severity or criterion difficulty against \code{"infit"} or \code{"outfit"} mean squares, matching the selected fit statistic.}
  \item{residualMap, residualPage, residualFlagged, residualDetails}{Show the signed Pearson residual of largest magnitude per person and level. Each page has up to 20 people and 10 levels. Optionally restrict to persons with an absolute residual of at least 2 or show the input rows for the displayed values. Ties use the first retained rating.}
  \item{mapsByCriterion, mapCriterion}{Use the criterion for both maps. In long data select its column from the other facets. In wide data use the score columns.}
  \item{raterFitPlot}{Plot rater infit against outfit with reference lines at one. Uses the fit statistic from the measure tables. JML always uses plug-in values.}
  \item{raterCategoryPlot, raterCategoryUnit}{Map the complete observed ratings by rater, either as percentages within each rater (\code{"percent"}) or counts (\code{"count"}). Available also in assignment inspection.}
  \item{fitStatistic}{Use \code{"posterior"} for MML posterior-integrated fit or \code{"plugin"} for mean squares at fitted person measures.}
  \item{ratingCounts}{Show observed rubric score counts for each person and each assigned rater, including during assignment inspection.}
  \item{biasHeatmap, biasContrasts, biasDirection}{Under \code{raterCriterionBias}, map signed extra severity or request FACETS Table 14 comparisons. Compare \code{"raters"} within each criterion or \code{"criteria"} within each rater. Differences are first minus second. Holm adjustment covers the tested contrasts in the selected direction.}
  \item{biasRatings, biasRaterLevel, biasCriterionLevel, biasWideLevel}{To list the input rows for one combination, select a rater ID and a criterion level (long) or criterion score column (wide). Expected ratings use the fitted model before the local shift.}
  \item{categoryUse, unexpectedRatings, raterAgreement}{Show category counts and mean finite person measures, large Pearson residuals, or exact agreement on ratings of the same essay or recording.}
  \item{saveScores, eapColumn, jmlColumn, fairColumn}{Write MML person EAP or the JML person measure and/or Fair(M) to named JASP computed columns. A blank name omits that column.}
  \item{categoryCurves, wrightMap}{Show the corresponding optional plot.}
  \item{residualPca, pcaGrouping}{Show first residual-contrast loadings by facet (\code{"facet"}), by joint facet combinations (\code{"overall"}) or both. Unavailable correlations are reported with their reason.}
  \item{plotHeight, plotWidth}{Standard JASP form fields retained for saved analyses. This module sets the initial size for each figure. Rater plots adapt their height to the number of raters on the page.}
  \item{specifyRange, ratingMin, ratingMax}{Use the scoring rubric endpoints. By default the range is inferred from the retained ratings. The model summary and rating counts identify the source of the endpoints. With a declared but unobserved category, a withheld common-threshold table retains the rubric transitions.}
  \item{...}{Named options from an older syntax version.}
}
\description{
Fits RSM and criterion-specific PCM by marginal or ordinary joint maximum likelihood, and criterion-specific GMFRM by marginal maximum likelihood with
mfrmr. Higher person measures indicate higher performance. Higher facet
measures indicate lower expected ratings at the same person measure.
}
\details{
The first 27 arguments follow the public 0.1.0 release. In particular, the
fourth argument is \code{commonPlan}. Use named arguments for options added
in development builds, for example \code{categoryUse = TRUE}.
}
\value{
The model summary records the engine version and estimation settings. When
inference is ready, the results include person and facet measure tables with
fit statistics, separation and reliability, and category thresholds. GMFRM also reports criterion discriminations and their model standard errors. Optional
outputs include adjusted scores, severity contrasts, diagnostic plots,
unexpected ratings, paired exact agreement and category use. Named person measure and
Fair(M) columns contain one person score on each matching row of the data.
}
