\name{ratingScale}
\alias{ratingScale}
\alias{ratingScaleInternal}
\title{Many-Facet Rating Scale Model}
\usage{
ratingScale(data = NULL, version = "1", categoryCurves = FALSE, categoryUse = FALSE,
  commonPlan = FALSE, compareRaters = FALSE,
  criteria = list(types = list(), value = list()),
  eapColumn = "", facets = list(types = list(), value = list()), fairAverage = FALSE, fairColumn = "",
  fitStatistic = "posterior", inspectOnly = FALSE, layout = "long",
  panelA = list(types = list(), value = list()), panelB = list(types = list(), value = list()),
  pcaGrouping = "facet", person = list(types = list(), value = ""), planCells = "", planMode = "observed",
  plotHeight = 320, plotWidth = 480,
  rater = list(types = list(), value = ""), raterAgreement = FALSE, ratingMax = 4, ratingMin = 0,
  residualPca = FALSE, responseId = list(types = list(), value = ""), saveScores = FALSE, score = list(types = list(), value = ""),
  showAssignment = FALSE, specifyRange = FALSE,
  unexpectedRatings = FALSE, wrightMap = FALSE, estimationMethod = "MML", jmlColumn = "",
  raterCriterionBias = FALSE, biasCriterion = "", raterForest = TRUE, ...)
}
\arguments{
  \item{raterForest}{Display all calibrated raters on a shared logit axis with individual 95 percent Wald intervals using model SEs.}
  \item{raterCriterionBias, biasCriterion}{Show fixed-calibration local rater-by-criterion bias and Holm-adjusted cell tests. For long data, select the criterion from the other fitted facets. Wide data use the criterion score columns.}
  \item{data}{Ratings with one score per row or one column per criterion.}
  \item{layout, criteria}{Use \code{"wide"} with one score column per criterion, or the default \code{"long"} with a single rating column.}
  \item{version}{JASP analysis syntax version.}
  \item{person, facets, score}{Person ID, other model facets and, for long-format data, the integer rating column.}
  \item{rater, responseId}{Optional rater facet and within-person performance identifier. The performance identifier distinguishes shared essays or recordings across raters.}
  \item{showAssignment, inspectOnly}{Show input rows and rater overlap. Wide input includes these details by default. Both layouts show the scoring counts. Inspection alone skips model fitting.}
  \item{fairAverage, commonPlan}{Show observed means and Fair(M). Optionally score each person on the same plan and transform their conditional person-measure interval to the rating scale.}
  \item{planMode, planCells}{Use \code{"observed"} for equal weight per distinct observed facet combination or \code{"custom"} for tab-separated rows with facet names as headers and an optional positive Weight column.}
  \item{compareRaters, panelA, panelB}{Compare two disjoint sets of calibrated rater IDs. Each set receives equal weights within the set. Positive differences in logits indicate higher severity in A.}
  \item{estimationMethod}{Use \code{"MML"} (default) or ordinary \code{"JML"}. JML uses plug-in fit and excludes people with only minimum or maximum scores from calibration.}
  \item{fitStatistic}{Use \code{"posterior"} for MML posterior-integrated fit or \code{"plugin"} for mean squares at fitted person measures.}
  \item{categoryUse, unexpectedRatings, raterAgreement}{Show category counts and mean finite person measures, large Pearson residuals, or exact agreement on matched performances.}
  \item{saveScores, eapColumn, jmlColumn, fairColumn}{Write MML person EAP or the JML person measure and/or Fair(M) to named JASP computed columns. A blank name omits that column.}
  \item{categoryCurves, wrightMap}{Show the corresponding optional plot.}
  \item{residualPca, pcaGrouping}{Show first residual-contrast loadings by facet (\code{"facet"}), by joint facet combinations (\code{"overall"}) or both. Unavailable correlations are reported with their reason.}
  \item{plotHeight, plotWidth}{JASP plot size options.}
  \item{specifyRange, ratingMin, ratingMax}{Use the scoring rubric endpoints. By default the range is inferred from the observed scores.}
  \item{...}{Named options from an older syntax version.}
}
\description{
Fits a common-threshold rating scale model by marginal or ordinary joint maximum likelihood with
mfrmr. Higher person measures indicate higher performance. Higher facet
measures indicate lower expected ratings at the same person measure.
}
\value{
The model summary records the engine version and estimation settings. When
inference is ready, the results include person and facet measure tables with
fit statistics, separation and reliability, and common thresholds. Optional
outputs include adjusted scores, severity contrasts, diagnostic plots,
unexpected ratings, paired exact agreement and category use. Named person measure and
Fair(M) columns contain one person score on each matching row of the data.
}
