.ratingReferencePlan <- function(fit, options) {
  facets <- fit$encoding$base_facets
  if (!identical(options$planMode, "custom"))
    return(unique(fit$encoding$retained_data[facets]))

  cells <- options$planCells
  if (!length(cells) || !nzchar(trimws(cells)))
    stop(gettextf("Paste a tab-separated plan with these facet headers: %s. Weight is optional.",
                  paste(facets, collapse = ", ")), call. = FALSE)
  .ratingWeightCells(cells)
}

.ratingWeightCells <- function(cells) {
  con <- textConnection(cells)
  on.exit(close(con))
  widths <- utils::count.fields(con, sep = "\t", quote = "\"", comment.char = "")
  if (length(widths) < 2L || any(widths != widths[1L], na.rm = TRUE))
    stop(gettext("Supply a header and one row per combination, using the same number of tab-separated cells."), call. = FALSE)
  plan <- utils::read.delim(text = cells, colClasses = "character", check.names = FALSE,
                            na.strings = character(), fill = FALSE)
  if ("Weight" %in% names(plan))
    plan[["Weight"]] <- suppressWarnings(as.numeric(plan[["Weight"]]))
  plan
}

.ratingFairTable <- function(jaspResults, fit, persons, options, inputs) {
  deps <- c(inputs, "fairAverage", "commonPlan", "planMode", "planCells")
  data <- persons[c("Person", "ObsCount", "ObsAvg", "FairM")]
  cols <- c(Person = gettext("Person"), ObsCount = gettext("Ratings"),
            ObsAvg = gettext("Observed mean"), FairM = gettext("Fair(M)"))
  note <- NULL
  if (isTRUE(options$commonPlan)) {
    fair <- tryCatch(mfrmr::fair_average_table(fit, facets = "Person", fair_se = TRUE,
      reference_plan = .ratingReferencePlan(fit, options)), error = identity)
    if (inherits(fair, "error")) {
      note <- gettextf("Common-plan scores unavailable: %s", conditionMessage(fair))
    } else {
      ref <- fair$reference_scores
      data <- cbind(data, ref[match(data$Person, ref$Person), c("Estimate", "Lower", "Upper", "Uncertainty")])
      cols <- c(cols, Estimate = gettext("Common-plan mean"), Lower = gettext("Lower bound"),
                Upper = gettext("Upper bound"), Uncertainty = gettext("Interval status"))
      note <- if (identical(fit$method, "JML")) gettextf("The common-plan mean uses each person's JML measure. The 95%% bounds transform a normal interval based on the person's model SE, holding calibration and plan weights fixed.") else
        gettextf("The common-plan mean uses each person's EAP. The 95%% bounds transform a conditional normal posterior interval, holding calibration and plan weights fixed. They describe the expected rating on the original scale.")
      plan <- fair$reference_plan
      # JASP column keys must stay distinct from arbitrary facet names.
      labels <- c(fit$encoding$base_facets, gettext("Normalized weight"))
      plan <- plan[c(fit$encoding$base_facets, "NormalizedWeight")]
      names(plan) <- paste0("plan", seq_along(plan))
      jaspResults[["referencePlan"]] <- .ratingScaleTable(gettext("Common rating plan"), plan,
        stats::setNames(labels, names(plan)), deps, 13)
    }
  }
  table <- .ratingScaleTable(gettext("Person fair averages"), data, cols, deps, 12,
                             intervalTitle = gettextf("Conditional 95%% interval for the common-plan mean"))
  table$addFootnote(gettext("Fair(M) is the model-expected rating at the mean facet locations on the original rating scale."))
  if (!is.null(note)) table$addFootnote(note)
  jaspResults[["fairScores"]] <- table
}

.ratingPanelContrast <- function(fit, rater, response, panelA, panelB) {
  if (!length(rater) || !nzchar(rater))
    stop(gettext("Assign the rater column to Rater ID to compare raters or panels."), call. = FALSE)
  a <- trimws(as.character(unlist(panelA, use.names = FALSE)))
  b <- trimws(as.character(unlist(panelB, use.names = FALSE)))
  if (!length(a) || !length(b))
    stop(gettext("Select at least one rater on each side."), call. = FALSE)
  if (anyDuplicated(c(a, b)))
    stop(gettext("Each rater can appear only once and on only one side."), call. = FALSE)
  unknown <- setdiff(c(a, b), fit$facets$Level[fit$facets$Facet == rater])
  if (length(unknown))
    stop(gettextf("No calibrated rating for: %s.", paste(unknown, collapse = ", ")), call. = FALSE)
  weights <- stats::setNames(c(rep(1/length(a), length(a)), rep(-1/length(b), length(b))), c(a, b))
  mfrmr::mfrm_contrasts(fit, list(AminusB = weights), facet = rater,
    response_id = if (length(response) && nzchar(response)) response)$estimates
}

.ratingPanelTable <- function(jaspResults, fit, options, inputs) {
  deps <- c(inputs, "compareRaters", "panelA", "panelB")
  title <- gettext("Rater severity contrast (A minus B)")
  name <- function(x) if (length(x) && nzchar(x)) decodeColNames(x)
  result <- tryCatch(.ratingPanelContrast(fit, name(options$rater), name(options$responseId),
                                          options$panelA, options$panelB), error = identity)
  if (inherits(result, "error")) {
    table <- .ratingScaleTable(title, data.frame(message = conditionMessage(result)),
                              c(message = gettext("Comparison status")), deps, 14)
  } else {
    result$SharedResponses <- .ratingPerformanceCount(result$SharedResponses, name(options$responseId))
    result$A <- paste(unlist(options$panelA), collapse = ", ")
    result$B <- paste(unlist(options$panelB), collapse = ", ")
    table <- .ratingScaleTable(title, result, c(A = gettext("Panel A"), B = gettext("Panel B"),
      Estimate = gettext("A minus B (logits)"), SE = gettext("Model SE"), Lower = gettext("Lower bound"),
      Upper = gettext("Upper bound"), SharedPersons = gettext("Shared persons"),
      SharedResponses = gettext("Shared performances"),
      if (identical(fit$method, "JML")) c(JMLInformativeSharedPersons = gettext("Informative shared persons")),
      Status = gettext("Inference status")), deps, 14,
      intervalTitle = gettextf("95%% Wald interval for A minus B (logits)"))
    table$addFootnote(gettextf("Weight per rater: +1/%1$d in A and -1/%2$d in B. A positive difference means A is more severe. The 95%% Wald interval uses the joint model covariance.",
                               length(options$panelA), length(options$panelB)))
    table$addFootnote(if (identical(fit$method, "JML")) gettext("Ordinary JML uses links in the observed assignments. Informative shared persons have ratings in both panels and a nonextreme total. Zero shared performances means there is no direct overlap on the same work.") else
      gettext("MML uses the common person population model and observed assignments. Zero shared performances indicates no direct performance overlap; other facets or persons can provide indirect links. Shared performances are unknown without complete performance IDs for the two panels."))
  }
  jaspResults[["panelContrast"]] <- table
}
