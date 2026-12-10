#
# Copyright (C) 2013-2025 University of Amsterdam
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 2 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.
#

# This is a generated file. Don't change it!

#' Many-Facet Rating Scale Model
#'
#' Fit a many-facet rating scale model with common category thresholds by marginal or joint maximum likelihood.
#'
#' @param categoryCurves, Show the model probability of each rating category across the latent scale.
#'    Defaults to \code{FALSE}.
#' @param compareRaters, Assign a Rater ID above. Select raters for each side. Each rater has equal weight within their panel.
#'    Defaults to \code{FALSE}.
#' @param criteria, Select the integer rating columns. Each column name identifies a criterion. A blank cell is a missing rating.
#' @param facets, Select additional facets such as task. For long data include the criterion here. Higher facet measures correspond to lower expected ratings.
#' @param fairAverage, Show the observed mean and Fair(M) on the original rating scale.
#'    Defaults to \code{FALSE}.
#' @param person, Identifies the person whose performance was rated.
#' @param planCells, Include a header for each model facet and optionally Weight. Paste tab-separated cells, with one row per combination.
#' @param rater, Select the rater here to inspect overlap. The rater is included as a model facet.
#' @param residualPca, Plot first-component loadings from correlations of person-averaged standardized residuals. A shared-person or variation problem can withhold an individual plot.
#'    Defaults to \code{FALSE}.
#' @param responseId, Identifies the same essay or recording within a person across raters. Used to count shared performances.
#' @param score, Integer rating for each observation. Ordinal category labels must give their numeric scores.
#' @param specifyRange, By default, the endpoints are the lowest and highest observed ratings. Enter the scoring rubric endpoints if either is absent.
#'    Defaults to \code{FALSE}.
#' @param wrightMap, Show persons and facet levels on the common logit scale.
#'    Defaults to \code{FALSE}.
#' @param ... options that are not an argument of this function: the options of an older version of the
#'   analysis, to be used together with `version`. They are upgraded to the options of this version.
#' @export
ratingScale <- function(
          data = NULL,
          version = "1",
          categoryCurves = FALSE,
          categoryUse = FALSE,
          commonPlan = FALSE,
          compareRaters = FALSE,
          criteria = list(types = list(), value = list()),
          eapColumn = "",
          facets = list(types = list(), value = list()),
          fairAverage = FALSE,
          fairColumn = "",
          fitStatistic = "posterior",
          inspectOnly = FALSE,
          layout = "long",
          panelA = list(types = list(), value = list()),
          panelB = list(types = list(), value = list()),
          pcaGrouping = "facet",
          person = list(types = list(), value = ""),
          planCells = "",
          planMode = "observed",
          plotHeight = 320,
          plotWidth = 480,
          rater = list(types = list(), value = ""),
          raterAgreement = FALSE,
          ratingMax = 4,
          ratingMin = 0,
          residualPca = FALSE,
          responseId = list(types = list(), value = ""),
          saveScores = FALSE,
          score = list(types = list(), value = ""),
          showAssignment = FALSE,
          specifyRange = FALSE,
          unexpectedRatings = FALSE,
          wrightMap = FALSE,
          estimationMethod = "MML",
          jmlColumn = "",
          raterCriterionBias = FALSE,
          biasCriterion = "",
          raterForest = TRUE,
          ...) {

   options <- mget(setdiff(names(formals(sys.function())), "..."), envir = environment(), inherits = FALSE)
   options <- c(options, list(...))
   if (!all(nzchar(names(options))) || anyDuplicated(names(options)))
      stop("The extra options given to ratingScale must be named, each name once.")
   if (...length() > 0L && missing(version))
      stop("ratingScale has no option ", paste(names(list(...)), collapse = ", "), ". Options of an older version need the `version` they were written for.")
   options[["data"]] <- NULL
   options[["version"]] <- NULL


   if (!jaspBase::jaspResultsCalledFromJasp() && !is.null(data)) {
      jaspBase::storeDataSet(data)
   }

   optionsWithFormula <- c("biasCriterion", "criteria", "estimationMethod", "facets", "fitStatistic", "layout", "panelA", "panelB", "pcaGrouping", "person", "planCells", "planMode", "rater", "responseId", "score")
   for (name in optionsWithFormula) {
      if ((name %in% optionsWithFormula) && inherits(options[[name]], "formula")) options[[name]] = jaspBase::jaspFormula(options[[name]], data)   }

   # Options not given in the call get their default from the form, which can depend on the other options.
   options <- options[names(options) %in% names(match.call())[-1L]]
   return(jaspBase::runWrappedAnalysis("jaspMfrmr", "ratingScale", "RatingScale.qml", options, version, TRUE))
}