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

#' G-study and D-study
#'
#' Compare two scoring plans on observed ratings. Persons are the objects of measurement, raters and tasks are random facets, and the selected rubric criteria are fixed.
#'
#' @param customWeights, The default composite is the equal-weight average. Supplied weights are used as entered; their sum determines the composite score scale.
#'    Defaults to \code{FALSE}.
#' @param responseId, In long format, use the same ID for all criteria scored on one essay or recording. Use a different ID for a second response to the same task by the same person.
#' @param ... options that are not an argument of this function: the options of an older version of the
#'   analysis, to be used together with `version`. They are upgraded to the options of this version.
generalizability <- function(
          data = NULL,
          version = "1",
          criteria = list(types = list(), value = list()),
          criterion = list(types = list(), value = ""),
          customWeights = FALSE,
          design = "crossed",
          layout = "wide",
          person = list(types = list(), value = ""),
          planPlot = TRUE,
          plotHeight = 320,
          plotWidth = 480,
          rater = list(types = list(), value = ""),
          ratersA = 2,
          ratersB = 1,
          responseId = list(types = list(), value = ""),
          score = list(types = list(), value = ""),
          showAssignment = FALSE,
          task = list(types = list(), value = ""),
          tasksA = 1,
          tasksB = 2,
          variancePlot = TRUE,
          weightCells = "",
          customProjection = FALSE,
          taskFrom = 1, taskTo = 6, taskBy = 1,
          raterFrom = 1, raterTo = 3, raterBy = 1,
          showRScript = FALSE,
          overlapMap = FALSE,
          overlapUnit = "performances",
          planGuide = FALSE,
          planTarget = 0.8,
          ...) {

   options <- mget(setdiff(names(formals(sys.function())), "..."), envir = environment(), inherits = FALSE)
   options <- c(options, list(...))
   if (!all(nzchar(names(options))) || anyDuplicated(names(options)))
      stop("The extra options given to generalizability must be named, each name once.")
   if (...length() > 0L && missing(version))
      stop("generalizability has no option ", paste(names(list(...)), collapse = ", "), ". Options of an older version need the `version` they were written for.")
   options[["data"]] <- NULL
   options[["version"]] <- NULL


   if (!jaspBase::jaspResultsCalledFromJasp() && !is.null(data)) {
      jaspBase::storeDataSet(data)
   }

   optionsWithFormula <- c("overlapUnit", "criteria", "criterion", "person", "rater", "responseId", "score", "task", "weightCells")
   for (name in optionsWithFormula) {
      if ((name %in% optionsWithFormula) && inherits(options[[name]], "formula")) options[[name]] = jaspBase::jaspFormula(options[[name]], data)   }

   # Options not given in the call get their default from the form, which can depend on the other options.
   options <- options[names(options) %in% names(match.call())[-1L]]
   return(jaspBase::runWrappedAnalysis("jaspMfrmr", "generalizability", "Generalizability.qml", options, version, TRUE))
}