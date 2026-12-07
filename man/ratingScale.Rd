\name{ratingScale}
\alias{ratingScale}
\alias{ratingScaleInternal}
\title{Many-Facet Rating Scale Model}
\usage{
ratingScale(data = NULL, version = "1", categoryCurves = FALSE,
  commonPlan = FALSE, compareRaters = FALSE,
  criteria = list(types = list(), value = list()),
  facets = list(types = list(), value = list()), fairAverage = FALSE, inspectOnly = FALSE, layout = "long",
  panelA = list(types = list(), value = list()), panelB = list(types = list(), value = list()),
  pcaGrouping = "facet", person = list(types = list(), value = ""), planCells = "", planMode = "observed",
  plotHeight = 320, plotWidth = 480,
  rater = list(types = list(), value = ""), ratingMax = 4, ratingMin = 0,
  residualPca = FALSE, responseId = list(types = list(), value = ""), score = list(types = list(), value = ""),
  showAssignment = FALSE, specifyRange = FALSE,
  wrightMap = FALSE, ...)
}
\arguments{
  \item{data}{Ratings with one score per row or one column per criterion.}
  \item{layout, criteria}{Use \code{"wide"} with one score column per criterion, or the default \code{"long"} with a single rating column.}
  \item{version}{JASP analysis syntax version.}
  \item{person, facets, score}{Person ID, other model facets and, for long-format data, the integer rating column.}
  \item{rater, responseId}{Optional rater facet and within-person performance identifier. The performance identifier distinguishes shared essays or recordings across raters.}
  \item{showAssignment, inspectOnly}{Show an input preview, counts and rater overlap. Wide input always shows these tables. Inspection alone skips model fitting.}
  \item{fairAverage, commonPlan}{Show observed means and Fair(M). Optionally score each person on the same plan and transform their conditional posterior interval to the rating scale.}
  \item{planMode, planCells}{Use \code{"observed"} for equal weight per distinct observed facet combination or \code{"custom"} for tab-separated rows with facet names as headers and an optional positive Weight column.}
  \item{compareRaters, panelA, panelB}{Compare two disjoint sets of calibrated rater IDs. Each set receives equal weights within the set. Positive differences in logits indicate higher severity in A.}
  \item{categoryCurves, wrightMap}{Show the corresponding optional plot.}
  \item{residualPca, pcaGrouping}{Show first residual-contrast loadings by facet (\code{"facet"}), by joint facet combinations (\code{"overall"}) or both. Unavailable correlations are reported with their reason.}
  \item{plotHeight, plotWidth}{JASP plot size options.}
  \item{specifyRange, ratingMin, ratingMax}{Use the scoring rubric endpoints. By default the range is inferred from the observed scores.}
  \item{...}{Named options from an older syntax version.}
}
\description{
Fits a common-threshold rating scale model by marginal maximum likelihood with
mfrmr. Higher person measures indicate higher performance. Higher facet
measures indicate lower expected ratings at the same person measure.
}
\value{
JASP results containing the calibration summary and, when inference is ready,
person EAP estimates and posterior standard deviations, facet measures, common
thresholds and selected plots. Optional tables describe person fair averages,
the common rating plan and a rater severity contrast with its overlap counts
and inference status.
}
