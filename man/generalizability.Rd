\name{generalizability}
\alias{generalizability}
\alias{generalizabilityInternal}
\title{G-study and D-study for Analytic Rubrics}
\usage{
generalizability(data = NULL, version = "1",
  criteria = list(types = list(), value = list()),
  criterion = list(types = list(), value = ""), customWeights = FALSE,
  design = "crossed", layout = "wide", person = list(types = list(), value = ""),
  planPlot = TRUE, plotHeight = 320, plotWidth = 480,
  rater = list(types = list(), value = ""), ratersA = 2, ratersB = 1,
  responseId = list(types = list(), value = ""), score = list(types = list(), value = ""),
  showAssignment = FALSE, task = list(types = list(), value = ""), tasksA = 1,
  tasksB = 2, variancePlot = TRUE, weightCells = "", customProjection = FALSE,
  taskFrom = 1, taskTo = 6, taskBy = 1, raterFrom = 1, raterTo = 3, raterBy = 1, showRScript = FALSE,
  overlapMap = FALSE, overlapUnit = "performances",
  planGuide = FALSE, planTarget = 0.8, ...)
}
\arguments{
  \item{overlapMap, overlapUnit}{Show pairwise counts of shared essays or recordings (\code{"performances"}) or shared persons (\code{"persons"}).}
  \item{planGuide, planTarget}{Optionally add a horizontal reference at a coefficient from zero to one on the D-study plot.}
  \item{showRScript}{Reproduce the fixed composite, variance components and scoring plans A and B in R.}
\item{data, version, ...}{Rating data, JASP syntax version and options from an older syntax version.}
\item{layout, criteria, criterion, score}{Use one score column per fixed rubric criterion in wide format, or assign criterion and score in long format.}
\item{person, rater, task, responseId}{Person, rater, task and optional within-person essay or recording ID. A long-format scoring occasion must have at most one rating per criterion.}
\item{design}{Use \code{"crossed"} for a common rater pool or \code{"nested"} for separate pools within task.}
\item{customWeights, weightCells}{Use equal weights summing to one by default. To specify the composite, paste tab-separated Criterion and Weight columns with one positive weight for every selected criterion. Supplied weights are used as entered.}
\item{ratersA, ratersB, tasksA, tasksB}{For each candidate plan, the number of raters and tasks per person. Crossed plans use the same raters across tasks. In nested plans the rater count applies to each task separately.}
\item{planPlot, variancePlot}{Show the D-study comparison and G-study variance plot, respectively.}
\item{plotHeight, plotWidth}{Standard JASP form fields retained for saved analyses. The module sets the initial size for both figures.}
\item{customProjection, taskFrom, taskTo, taskBy, raterFrom, raterTo, raterBy}{Calculate G and Phi for each combination of the two integer ranges. The bounds and increments are per person for tasks and per person or task for raters according to the design.}
\item{showAssignment}{Show scoring sheet and rater overlap before complete-occasion selection.}
}
\description{
Estimates composite variance components from observed ratings by Henderson Method 1.
Raters and tasks are random facets. Criteria and weights are fixed. Only scoring
occasions with all criterion scores and model IDs contribute.
}
\value{JASP tables and optional figures for variance components, observed coefficients,
projected G and Phi, relative and absolute SEM and per-person rating effort.}
