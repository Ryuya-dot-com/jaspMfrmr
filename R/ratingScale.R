.ratingScaleFit <- function(dataset, options, decode = identity, input = .ratingScaleInput(dataset, options, decode)) {
  minScore <- if (isTRUE(options$specifyRange)) options$ratingMin
  maxScore <- if (isTRUE(options$specifyRange)) options$ratingMax
  method <- if (is.null(options$estimationMethod)) "MML" else match.arg(options$estimationMethod, c("MML", "JML"))
  notes <- character()
  fit <- tryCatch(withCallingHandlers(
    mfrmr::fit_mfrm(input$data, person = input$person, facets = input$facets, score = input$score,
                    model = "RSM", method = method, rating_min = minScore, rating_max = maxScore),
    warning = function(w) {
      notes <<- c(notes, conditionMessage(w))
      invokeRestart("muffleWarning")
    }), error = function(e) .quitAnalysis(gettext(conditionMessage(e))))
  list(fit = fit, warnings = unique(notes), sourceRows = input$source[fit$encoding$retained_rows])
}

.ratingScaleTable <- function(title, data, columns, dependencies, position, intervalTitle = NULL) {
  table <- createJaspTable(title = title, dependencies = dependencies, position = position)
  for (key in names(columns)) {
    type <- if (inherits(data[[key]], "mixed")) "mixed" else if (is.integer(data[[key]])) "integer" else if (is.numeric(data[[key]])) "number" else "string"
    table$addColumnInfo(name = key, title = columns[[key]], type = type,
                        overtitle = if (key %in% c("Lower", "Upper")) intervalTitle)
  }
  # Translate engine status values only; facet levels and other user data are labels.
  for (key in intersect(names(columns), c("Status", "Uncertainty")))
    data[[key]] <- .ratingStatus(data[[key]])
  for (key in intersect(names(columns), c("GStatus", "PhiStatus")))
    data[[key]] <- gettext(data[[key]])
  table$setData(data[names(columns)])
  table
}

ratingScaleInternal <- function(jaspResults, dataset, options) {
  .ratingCitations(jaspResults)
  wide <- identical(options$layout, "wide")
  selection <- c("layout", "person", "facets", "rater", "responseId", if (wide) "criteria" else "score")
  inputs <- c(selection, "estimationMethod", "specifyRange", "ratingMin", "ratingMax", "inspectOnly")
  scores <- if (wide) unlist(options$criteria) else options$score
  if (!length(options$person) || !nzchar(options$person) ||
      (!wide && !any(nzchar(c(options$rater, unlist(options$facets))))) ||
      !length(scores) || !all(nzchar(scores))) {
    jaspResults[["instructions"]] <- createJaspHtml(
      text = if (wide) gettext("Assign a person ID and the criterion score columns.")
             else gettext("Assign a person ID, a rater or other facet, and a rating."),
      dependencies = selection)
    .ratingSaveScores(jaspResults, dataset, options, inputs)
    return()
  }
  inspect <- isTRUE(options$inspectOnly)
  problem <- tryCatch({
    input <- NULL
    if (is.null(jaspResults[["scoringSheet"]])) {
      input <- .ratingScaleInput(dataset, options, decodeColNames)
      .ratingScaleShowAudit(jaspResults, input, options, c(inputs, "showAssignment"),
                            details = wide || isTRUE(options$showAssignment) || inspect)
    }
    if (!inspect && is.null(jaspResults[["calibration"]])) {
      if (is.null(input)) input <- .ratingScaleInput(dataset, options, decodeColNames)
      calibration <- .ratingScaleFit(dataset, options, input = input)
      jaspResults[["calibration"]] <- createJaspState(calibration, dependencies = inputs)
    }
    NULL
  }, validationError = identity)
  if (!is.null(problem)) {
    if (!isTRUE(options$saveScores)) stop(problem)
    jaspResults[["scoreWarning"]] <- createJaspHtml(
      title = gettext("Person scores are unavailable"), text = htmltools::htmlEscape(conditionMessage(problem)),
      elementType = "errorMsg", dependencies = c(inputs, "saveScores"), position = 0)
  }
  if (inspect || !is.null(problem)) {
    .ratingSaveScores(jaspResults, dataset, options, inputs)
    return()
  }
  calibration <- jaspResults[["calibration"]]$object
  fit <- calibration$fit
  persons <- as.data.frame(fit, component = "person")
  jml <- identical(fit$method, "JML")
  extreme <- jml & persons$ExtremeFlag != 0L
  if (any(extreme)) {
    # The engine's calibration counts omit extremes. Their observed ratings are known.
    retained <- fit$encoding$retained_data
    counts <- table(as.character(retained[[fit$encoding$person_col]]))
    persons$ObsCount[extreme] <- as.integer(counts[as.character(persons$Person[extreme])])
    persons$ObsAvg[extreme] <- ifelse(persons$ExtremeFlag[extreme] < 0, fit$rating_min, fit$rating_max)
    persons$Estimate[extreme] <- NA_real_
  }

  if (is.null(jaspResults[["overview"]])) {
    overview <- data.frame(ratings = fit$n_obs, persons = fit$n_person, minimum = fit$rating_min,
      maximum = fit$rating_max, subsets = fit$connectivity$n_subsets, zero = sum(persons$ExtremeFlag == -1L),
      perfect = sum(persons$ExtremeFlag == 1L), converged = if (fit$converged) gettext("Yes") else gettext("No"),
      readiness = if (fit$readiness$ready) gettext("Ready") else gettext("Review required"))
    table <- .ratingScaleTable(gettext("Model summary"), overview, c(ratings = gettext("Ratings"),
      persons = gettext("Persons"), minimum = gettext("Minimum category"), maximum = gettext("Maximum category"),
      subsets = gettext("Connected subsets"), zero = gettext("All minimum"), perfect = gettext("All maximum"),
      converged = gettext("Converged"), readiness = gettext("Inference")), inputs, 2)
    table$addFootnote(gettextf("mfrmr %1$s. Model: %2$s with common thresholds. Calibration: %3$s. Person scores: %4$s.",
      as.character(utils::packageVersion("mfrmr")), fit$model, fit$method, fit$score_method))
    if (jml)
      table$addFootnote(gettextf("Ordinary JML used %1$d of %2$d ratings for calibration. Persons with only minimum or only maximum ratings have no finite measure. No extreme-score adjustment was applied.",
        sum(fit$person$ObsCount), fit$n_obs))
    for (note in calibration$warnings)
      table$addFootnote(.ratingEngineWarning(note))
    if (!fit$readiness$ready)
      table$addFootnote(gettextf("Measures and plots withheld: %s.", paste(.ratingStatus(fit$readiness$reason_codes), collapse = "; ")))
    jaspResults[["overview"]] <- table
  }
  if (isTRUE(options$compareRaters) && is.null(jaspResults[["panelContrast"]]))
    .ratingPanelTable(jaspResults, fit, options, inputs)
  if (isTRUE(options$categoryUse) && is.null(jaspResults[["categoryUse"]]))
    jaspResults[["categoryUse"]] <- .ratingCategoryTable(fit, wide, c(inputs, "categoryUse"))
  if (isTRUE(options$raterCriterionBias) && is.null(jaspResults[["raterCriterionBias"]]))
    jaspResults[["raterCriterionBias"]] <- .ratingBiasTable(fit, options, wide,
      c(inputs, "raterCriterionBias", "biasCriterion"))
  if (!fit$readiness$ready) {
    .ratingSaveScores(jaspResults, dataset, options, inputs)
    return()
  }
  if (!identical(options$raterForest, FALSE) && length(options$rater) && nzchar(options$rater) &&
      is.null(jaspResults[["raterForest"]]))
    jaspResults[["raterForest"]] <- .ratingForest(fit, decodeColNames(options$rater), c(inputs, "raterForest"))
  if (isTRUE(options$fairAverage) && is.null(jaspResults[["fairScores"]]))
    .ratingFairTable(jaspResults, fit, persons, options, inputs)

  fitCols <- if (jml || identical(options$fitStatistic, "plugin"))
    c(InfitMnSq = gettext("Plug-in infit MnSq"), OutfitMnSq = gettext("Plug-in outfit MnSq"))
  else c(PostInfitMnSq = gettext("Posterior infit MnSq"), PostOutfitMnSq = gettext("Posterior outfit MnSq"))
  if (is.null(jaspResults[["personDetails"]])) {
    deps <- c(inputs, "fitStatistic", "fairAverage")
    details <- createJaspContainer(title = gettext("Person score details"), dependencies = deps,
                                   position = 24, initCollapsed = TRUE)
    ratingCols <- if (!isTRUE(options$fairAverage))
      c(ObsCount = gettext("Ratings"), ObsAvg = gettext("Observed mean"), FairM = gettext("Fair(M)"))
    scoreCols <- if (jml) c(Estimate = gettext("JML measure (logits)"), ModelSE = gettext("Model SE"))
                 else c(EAP = gettext("EAP (logits)"), PosteriorSD = gettext("Posterior SD"))
    details[["personMeasures"]] <- .ratingScaleTable(gettext("Person measures"), persons,
      c(Person = gettext("Person"), scoreCols, ratingCols, fitCols), deps, 1)
    jaspResults[["personDetails"]] <- details
  }
  if (is.null(jaspResults[["facetMeasures"]])) {
    facets <- as.data.frame(fit, component = "facets")
    jaspResults[["facetMeasures"]] <- .ratingScaleTable(gettext("Facet measures"), facets,
      c(Facet = gettext("Facet"), Level = gettext("Level"), Estimate = gettext("Measure (logits)"),
        ModelSE = gettext("Model SE"),
        ObsCount = if (any(extreme)) gettext("Calibration ratings") else gettext("Ratings"),
        ObsAvg = if (any(extreme)) gettext("Calibration rating mean") else gettext("Observed mean"),
        FairM = gettext("Fair(M)"), fitCols), c(inputs, "fitStatistic"), 3)
  }
  if (is.null(jaspResults[["thresholds"]])) {
    steps <- as.data.frame(fit, component = "steps")
    table <- .ratingScaleTable(gettext("Common category thresholds"), steps,
      c(FromCategory = gettext("From"), ToCategory = gettext("To"), Estimate = gettext("Threshold (logits)"),
        ModelSE = gettext("Model SE")), inputs, 5)
    reversed <- which(diff(steps$Estimate) < 0) + 1L
    if (length(reversed))
      table$addFootnote(gettextf("Thresholds out of order: the threshold entering category %s is lower than the preceding threshold.",
        paste(steps$ToCategory[reversed], collapse = ", ")))
    jaspResults[["thresholds"]] <- table
  }
  showUnexpected <- isTRUE(options$unexpectedRatings) && is.null(jaspResults[["unexpected"]])
  if (is.null(jaspResults[["separation"]]) || showUnexpected) {
    diagnostics <- mfrmr::diagnose_mfrm(fit)
    if (is.null(jaspResults[["separation"]]))
      jaspResults[["separation"]] <- .ratingSeparationTable(fit, diagnostics, inputs,
        if (length(options$rater) && nzchar(options$rater)) decodeColNames(options$rater))
    if (showUnexpected) {
      sourceRows <- calibration$sourceRows
      if (is.null(sourceRows))
        sourceRows <- .ratingScaleInput(dataset, options, decodeColNames)$source[fit$encoding$retained_rows]
      jaspResults[["unexpected"]] <- .ratingUnexpectedTable(fit, diagnostics,
        if (length(options$responseId) && nzchar(options$responseId)) decodeColNames(options$responseId),
        sourceRows, c(inputs, "unexpectedRatings"))
    }
  }
  if (isTRUE(options$raterAgreement) && is.null(jaspResults[["agreement"]]))
    jaspResults[["agreement"]] <- .ratingAgreementTable(fit,
      if (length(options$rater) && nzchar(options$rater)) decodeColNames(options$rater),
      if (length(options$responseId) && nzchar(options$responseId)) decodeColNames(options$responseId),
      c(inputs, "raterAgreement"))
  if (isTRUE(options$residualPca) && is.null(jaspResults[["pcaSummary"]]))
    .ratingResidualPca(jaspResults, fit, options$pcaGrouping, c(inputs, "residualPca", "pcaGrouping"))
  types <- c(wrightMap = "wright", categoryCurves = "category_curves")
  titles <- c(wrightMap = gettext("Wright map"), categoryCurves = gettext("Category probability curves"))
  for (key in names(types)) {
    if (isTRUE(options[[key]]) && is.null(jaspResults[[key]])) {
      figure <- createJaspPlot(title = titles[[key]], width = 610, height = 420,
                               dependencies = c(inputs, key), position = 5 + match(key, names(types)))
      jaspResults[[key]] <- figure
      figure$plotObject <- .ratingScalePlot(fit, types[[key]], wide)
    }
  }
  .ratingSaveScores(jaspResults, dataset, options, inputs, persons)
}
