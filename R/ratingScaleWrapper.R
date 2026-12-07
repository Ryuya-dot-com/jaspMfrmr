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
#' Fit a many-facet rating scale model by marginal maximum likelihood. Each row represents one rating. All facets share the same category thresholds.
#'
#' @param categoryCurves, Show the model probability of each rating category across the latent scale.
#'    Defaults to \code{FALSE}.
#' @param facets, Select one or more facets, such as rater or criterion. Higher facet measures correspond to lower expected ratings.
#' @param person, Identifies the person whose performance was rated.
#' @param score, Integer rating for each observation. Ordinal category labels must give their numeric scores.
#' @param specifyRange, By default, the endpoints are the lowest and highest observed ratings. Enter the scoring rubric endpoints if either is absent.
#'    Defaults to \code{FALSE}.
#' @param wrightMap, Show persons and facet levels on the common logit scale.
#'    Defaults to \code{FALSE}.
#' @param ... options that are not an argument of this function: the options of an older version of the
#'   analysis, to be used together with `version`. They are upgraded to the options of this version.
ratingScale <- function(
          data = NULL,
          version = "1",
          categoryCurves = FALSE,
          facets = list(types = list(), value = list()),
          person = list(types = list(), value = ""),
          plotHeight = 320,
          plotWidth = 480,
          ratingMax = 4,
          ratingMin = 0,
          score = list(types = list(), value = ""),
          specifyRange = FALSE,
          wrightMap = FALSE,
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

   optionsWithFormula <- c("facets", "person", "score")
   for (name in optionsWithFormula) {
      if ((name %in% optionsWithFormula) && inherits(options[[name]], "formula")) options[[name]] = jaspBase::jaspFormula(options[[name]], data)   }

   # Options not given in the call get their default from the form, which can depend on the other options.
   options <- options[names(options) %in% names(match.call())[-1L]]
   return(jaspBase::runWrappedAnalysis("jaspMfrmr", "ratingScale", "RatingScale.qml", options, version, TRUE))
}