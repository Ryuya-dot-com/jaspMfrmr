\name{ratingScale}
\alias{ratingScale}
\alias{ratingScaleInternal}
\title{Many-Facet Rating Scale Model}
\usage{
ratingScale(data = NULL, version = "1", categoryCurves = FALSE,
  facets = list(types = list(), value = list()), person = list(types = list(), value = ""),
  plotHeight = 320, plotWidth = 480, ratingMax = 4, ratingMin = 0,
  score = list(types = list(), value = ""), specifyRange = FALSE,
  wrightMap = FALSE, ...)
}
\arguments{
  \item{data}{Long-format ratings, one row per observation.}
  \item{version}{JASP analysis syntax version.}
  \item{person, facets, score}{Person ID, one or more facet columns, and the integer rating column.}
  \item{categoryCurves, wrightMap}{Show the corresponding optional plot.}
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
thresholds and selected plots.
}
