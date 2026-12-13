.ratingScaleFit <- function(dataset, options, decode = identity, input = .ratingScaleInput(dataset, options, decode)) {
  minScore <- if (isTRUE(options$specifyRange)) options$ratingMin
  maxScore <- if (isTRUE(options$specifyRange)) options$ratingMax
  method <- if (is.null(options$estimationMethod)) "MML" else match.arg(options$estimationMethod, c("MML", "JML"))
  model <- if (is.null(options$measurementModel)) "RSM" else match.arg(options$measurementModel, c("RSM", "PCM", "GMFRM"))
  if (model != "RSM" && !length(input$criterion))
    .quitAnalysis(gettext("Assign the criterion column to Other facets and select it for the model parameters."))
  if (model == "GMFRM" && method != "MML")
    .quitAnalysis(gettext("Select marginal maximum likelihood (MML) for the criterion-discrimination model."))
  if (is.null(utils::getS3method("coef", "mfrm_contrasts", optional = TRUE, envir = asNamespace("mfrmr"))))
    .quitAnalysis(gettext("Restore the mfrmr revision specified in the module lockfile and reopen the analysis."))
  anchors <- .ratingFixedAnchors(options, input)
  notes <- character()
  fit <- tryCatch(withCallingHandlers(
    mfrmr::fit_mfrm(input$data, person = input$person, facets = input$facets, score = input$score,
                    model = model, method = method, anchors = anchors, rating_min = minScore, rating_max = maxScore,
                    # GMFRM defaults to its slope facet for steps, even when the column is named "Common" or "RSM".
                    step_facet = if (model == "PCM") input$criterion,
                    slope_facet = if (model == "GMFRM") input$criterion),
    warning = function(w) {
      notes <<- c(notes, conditionMessage(w))
      invokeRestart("muffleWarning")
    }), error = function(e) {
      msg <- .ratingSourceMessage(conditionMessage(e), options)
      prefix <- "Unmatched anchor in retained ratings: "
      if (startsWith(msg, prefix))
        .quitAnalysis(gettextf("No retained rating matches this anchor: %s.", substring(msg, nchar(prefix) + 1L)))
      .quitAnalysis(.ratingEngineWarning(msg))
    })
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
  selection <- c("layout", "person", "facets", "rater", "responseId", "personIsPerformance", if (wide) "criteria" else "score")
  inputs <- c(selection, "measurementModel", "modelCriterion", "estimationMethod", "specifyRange", "ratingMin", "ratingMax", "inspectOnly", "useAnchors", "anchorCells")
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
      .ratingScaleShowAudit(jaspResults, input, options, c(inputs, "showAssignment", "overlapMap", "overlapUnit", "matchedWork"),
                            details = wide || isTRUE(options$showAssignment) || isTRUE(options$overlapMap) || isTRUE(options$matchedWork) || inspect)
    }
    needCounts <- isTRUE(options$ratingCounts) && is.null(jaspResults[["ratingCounts"]])
    needMap <- isTRUE(options$raterCategoryPlot) && is.null(jaspResults[["raterCategories"]])
    needWork <- isTRUE(options$matchedWork) && is.null(jaspResults[["matchedWork"]])
    if (needCounts || needMap || needWork) {
      if (is.null(input)) input <- .ratingScaleInput(dataset, options, decodeColNames)
      observed <- .ratingObservedRatings(input, options)
      countDeps <- c(selection, "specifyRange", "ratingMin", "ratingMax")
      if (needWork)
        jaspResults[["matchedWork"]] <- .ratingMatchedWork(input, observed, options,
          c(countDeps, "matchedWork", "workPerson", "workResponse", "workFacet",
            "workLevel", "workWideCriterion", "workDifferences", "workPage"))
      if (needCounts)
        jaspResults[["ratingCounts"]] <- .ratingCountTables(input, options, c(countDeps, "ratingCounts"), observed)
      if (needMap)
        jaspResults[["raterCategories"]] <- .ratingRaterCategories(input, observed, options,
          c(countDeps, "raterCategoryPlot", "raterCategoryUnit"))
    }
    if (isTRUE(options$compareRaters) && isTRUE(options$showPanelLinks) && is.null(jaspResults[["panelLinks"]])) {
      if (is.null(input)) input <- .ratingScaleInput(dataset, options, decodeColNames)
      .ratingShowPanelLinks(jaspResults, input, options, c(selection, "compareRaters", "panelA", "panelB", "showPanelLinks"))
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
  if (isTRUE(options$showRScript) && is.null(jaspResults[["modelScript"]]))
    .showModelScript(jaspResults, .ratingModelScript(fit, options, decodeColNames),
      c(inputs, "compareRaters", "panelA", "panelB", "benchmarkSensitivity"))
  e <- fit$encoding
  labels <- if (wide) .ratingWideLabels(names(e$retained_data), utils::tail(e$base_facets, 1L), e$score_col)
  response <- .ratingResponseId(options)
  if (length(response)) response <- decodeColNames(response)
  anchors <- e$anchor_application$individual
  if (NROW(anchors) && is.null(jaspResults[["anchorLocations"]])) {
    display <- anchors
    if (!"Person" %in% e$base_facets) display$Facet[display$Facet == "Person"] <- e$person_col
    display$Facet <- .ratingLabels(display$Facet, labels)
    table <- .ratingScaleTable(gettext("Fixed reference locations"), display,
      c(Facet = gettext("Facet"), Level = gettext("Level"), Anchor = gettext("Fixed location (logits)")), inputs, 3)
    table$addFootnote(gettext("These values were supplied from a reference calibration. Model uncertainty is conditional on the supplied values."))
    jaspResults[["anchorLocations"]] <- table
  }
  persons <- as.data.frame(fit, component = "person")
  jml <- identical(fit$method, "JML")
  fixedAbility <- persons$ScoreMethod == "fixed_anchor"
  extreme <- jml & persons$ExtremeFlag != 0L & !fixedAbility
  if (any(extreme)) {
    # Diagnostic counts omit free extremes. Their observed ratings are known.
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
    table$addFootnote(.ratingRangeNote(c(fit$rating_min, fit$rating_max),
      range(e$retained_data[[e$score_col]]), options$specifyRange))
    version <- as.character(utils::packageVersion("mfrmr"))
    if (fit$model == "RSM")
      table$addFootnote(gettextf("mfrmr %1$s. Model: %2$s with common thresholds. Calibration: %3$s. Person scores: %4$s.",
        version, fit$model, fit$method, fit$score_method))
    else
      table$addFootnote(gettextf("mfrmr %1$s. Model: %2$s. Thresholds by %3$s. Calibration: %4$s. Person scores: %5$s.",
        version, if (fit$model == "GPCM") "GMFRM" else "PCM", .ratingLabels(e$step_facet, labels), fit$method, fit$score_method))
    if (jml) {
      counts <- fit$summary
      # The engine can recover row counts for fits cached before mfrmr 0.4.2.
      if (is.null(counts$CalibrationRows)) counts <- summary(fit)$overview
      table$addFootnote(gettextf("Ordinary JML used %1$d of %2$d ratings for calibration. Freely estimated persons with only minimum or only maximum ratings have no finite measure. Ratings of fixed persons contribute to calibration. No extreme-score adjustment was applied.",
        counts$CalibrationRows, counts$N))
      if (isTRUE(counts$FitDiagnosticRows != counts$CalibrationRows))
        table$addFootnote(gettextf("Infit and outfit used %d ratings. Ratings with negligible model variance can contribute to calibration but are excluded from these diagnostics.",
          counts$FitDiagnosticRows))
    }
    for (note in calibration$warnings)
      table$addFootnote(.ratingEngineWarning(.ratingSourceMessage(note, options)))
    if (!fit$readiness$ready)
      table$addFootnote(gettextf("Measures and plots withheld: %s.", paste(.ratingStatus(fit$readiness$reason_codes), collapse = "; ")))
    if ("unobserved_step_category" %in% fit$readiness$reason_codes)
      table$addFootnote(gettext("Open Rating diagnostics and select Use of rating categories to locate unused scores. Check the endpoints under Specify possible rating range against the rubric."))
    jaspResults[["overview"]] <- table
  }
  if (isTRUE(options$compareRaters) && is.null(jaspResults[["panelContrast"]]))
    .ratingPanelTable(jaspResults, fit, options, inputs, response)
  if (isTRUE(options$compareRaters) && isTRUE(options$benchmarkSensitivity) && is.null(jaspResults[["benchmarkSensitivity"]]))
    jaspResults[["benchmarkSensitivity"]] <- .ratingBenchmarkTable(fit, options, inputs)
  fitCols <- .ratingFitColumns(jml, options$fitStatistic)
  needPathway <- isTRUE(options$pathwayMap) && is.null(jaspResults[["pathway"]])
  needResidual <- isTRUE(options$residualMap) && is.null(jaspResults[["residualMap"]])
  if (needPathway || needResidual) {
    mapDeps <- c(inputs, "mapsByCriterion", "mapCriterion")
    facet <- .ratingMapFacet(fit, options, wide, decodeColNames)
    reason <- if (!length(facet)) {
      if (isTRUE(options$mapsByCriterion)) gettext("Assign the criterion to Other facets, then select it for the maps.")
      else gettext("Assign a rater ID to show this plot.")
    } else if (!fit$readiness$ready) gettext("Check the model summary. The diagnostic map requires a model ready for interpretation.")
    if (needPathway)
      jaspResults[["pathway"]] <- .ratingPathwayMap(fit, facet, options, fitCols,
        c(mapDeps, "pathwayMap", "pathwayStatistic", "fitStatistic"), reason)
    if (needResidual) {
      sourceRows <- calibration$sourceRows
      if (is.null(sourceRows))
        sourceRows <- .ratingScaleInput(dataset, options, decodeColNames)$source[fit$encoding$retained_rows]
      jaspResults[["residualMap"]] <- .ratingResidualMap(fit, facet, options,
        c(mapDeps, "residualMap", "residualPage", "residualFlagged", "residualDetails"), reason,
        sourceRows, response, labels)
    }
  }
  if (isTRUE(options$raterFitPlot) && is.null(jaspResults[["raterFit"]])) {
    rater <- if (length(options$rater) && nzchar(options$rater)) decodeColNames(options$rater)
    jaspResults[["raterFit"]] <- .ratingRaterFit(fit, rater, fitCols, c(inputs, "fitStatistic", "raterFitPlot"))
  }
  if (isTRUE(options$categoryUse) && is.null(jaspResults[["categoryUse"]]))
    jaspResults[["categoryUse"]] <- .ratingCategoryTable(fit, wide, c(inputs, "categoryUse"), labels)
  if (isTRUE(options$precisionCurve) && is.null(jaspResults[["precision"]]))
    jaspResults[["precision"]] <- .ratingPrecision(fit, options, c(inputs, "precisionCurve", "precisionMetric",
      "precisionTheta", "precisionCustom", "precisionPlanA", "precisionPlanB"))
  if (isTRUE(options$raterCriterionBias))
    .ratingBiasResults(jaspResults, fit, options, wide, c(inputs, "raterCriterionBias", "biasCriterion"),
                       calibration$sourceRows, response, labels)
  # Keep requested results above the default plots and the expandable tables.
  forest <- !identical(options$raterForest, FALSE) && length(options$rater) && nzchar(options$rater)
  focus <- NULL
  focusOption <- if (wide) "shownWideCriterion" else "shownCriterion"
  if (fit$model != "RSM") {
    selected <- options[[focusOption]]
    if (length(selected) && nzchar(selected))
      focus <- if (wide) decodeColNames(selected) else selected
  }
  details <- jaspResults[["modelDetails"]]
  if (is.null(details) && (fit$readiness$ready || fit$model != "RSM" ||
                           "unobserved_step_category" %in% fit$readiness$reason_codes)) {
    collapsed <- forest && fit$readiness$ready && fit$model == "RSM" &&
      !any(diff(fit$steps$Estimate) < 0, na.rm = TRUE)
    details <- createJaspContainer(title = gettext("Facet measures, separation and thresholds"),
      dependencies = c(inputs, "fitStatistic", "raterForest", if (fit$model != "RSM") focusOption),
      position = 51, initCollapsed = collapsed)
    jaspResults[["modelDetails"]] <- details
  }
  if (fit$model != "RSM") {
    if (is.null(details[["thresholds"]]))
      details[["thresholds"]] <- .ratingCriterionThresholds(fit, c(inputs, focusOption), focus)
  } else if (!is.null(details) && is.null(details[["thresholds"]])) {
    steps <- as.data.frame(fit, component = "steps")
    if (!fit$readiness$ready) {
      steps$Estimate[] <- NA_real_
      steps$ModelSE[] <- NA_real_
    }
    table <- .ratingScaleTable(gettext("Common category thresholds"), steps,
      c(FromCategory = gettext("From"), ToCategory = gettext("To"), Estimate = gettext("Threshold (logits)"),
        ModelSE = gettext("Model SE")), inputs, 5)
    reversed <- which(diff(steps$Estimate) < 0) + 1L
    if (length(reversed))
      table$addFootnote(gettextf("Thresholds out of order: the threshold entering category %s is lower than the preceding threshold.",
        paste(steps$ToCategory[reversed], collapse = ", ")))
    if (!fit$readiness$ready) {
      missing <- setdiff(c(fit$rating_min, steps$ToCategory), e$retained_data[[e$score_col]])
      table$addFootnote(gettextf("No retained ratings in categories %s. Common threshold estimates and standard errors are withheld.",
                                 paste(missing, collapse = ", ")))
    }
    details[["thresholds"]] <- table
  }
  if (!fit$readiness$ready) {
    .ratingSaveScores(jaspResults, dataset, options, inputs)
    return()
  }
  if (forest && is.null(jaspResults[["raterForest"]]))
    jaspResults[["raterForest"]] <- .ratingForest(fit, decodeColNames(options$rater), c(inputs, "raterForest"))
  if (isTRUE(options$fairAverage)) {
    compare <- isTRUE(options$scoreComparison) && is.null(jaspResults[["scoreComparison"]])
    deps <- c(inputs, "fairAverage", "commonPlan", "planMode", "planCells")
    if (is.null(jaspResults[["fairScores"]]) || (compare && is.null(jaspResults[["fairScoreData"]])))
      .ratingFairTable(jaspResults, fit, persons, options, deps, labels)
    if (compare)
      jaspResults[["scoreComparison"]] <- .ratingPersonComparison(fit, jaspResults[["fairScoreData"]]$object,
        options, c(deps, "scoreComparison", "scorePerson"))
  }

  if (is.null(jaspResults[["personDetails"]])) {
    deps <- c(inputs, "fitStatistic", "fairAverage")
    personDetails <- createJaspContainer(title = gettext("Person score details"), dependencies = deps,
                                         position = 52, initCollapsed = TRUE)
    ratingCols <- if (!isTRUE(options$fairAverage))
      c(ObsCount = gettext("Ratings"), ObsAvg = gettext("Observed mean"), FairM = gettext("Fair(M)"))
    scoreCols <- if (jml) c(Estimate = gettext("JML measure (logits)"), ModelSE = gettext("Model SE"))
                 else c(EAP = gettext("EAP (logits)"), PosteriorSD = gettext("Posterior SD"))
    showExtremes <- jml && any(persons$ExtremeFlag != 0L)
    if (showExtremes) {
      persons$ExtremeScore <- ""
      persons$ExtremeScore[persons$ExtremeFlag == -1L] <- gettext("All ratings at minimum")
      persons$ExtremeScore[persons$ExtremeFlag == 1L] <- gettext("All ratings at maximum")
    }
    if (any(fixedAbility)) {
      persons$LocationSource <- ifelse(fixedAbility, gettext("Fixed"),
        ifelse(extreme, gettext("Unavailable"), gettext("Estimated")))
      persons$ModelSE[fixedAbility] <- NA_real_
    }
    personDetails[["personMeasures"]] <- .ratingScaleTable(gettext("Person measures"), persons,
      c(Person = gettext("Person"), scoreCols, if (showExtremes) c(ExtremeScore = gettext("Extreme score")),
        if (any(fixedAbility)) c(LocationSource = gettext("Location source")), ratingCols, fitCols), deps, 1)
    jaspResults[["personDetails"]] <- personDetails
  }
  if (is.null(details[["facetMeasures"]])) {
    facets <- as.data.frame(fit, component = "facets")
    if (NROW(anchors)) {
      fixed <- rep(FALSE, nrow(facets))
      for (key in unique(anchors$Facet))
        fixed <- fixed | (facets$Facet == key & facets$Level %in% anchors$Level[anchors$Facet == key])
      facets$LocationSource <- ifelse(fixed, gettext("Fixed"), gettext("Estimated"))
      facets$ModelSE[fixed] <- NA_real_
    }
    facets$Facet <- .ratingLabels(facets$Facet, labels)
    table <- .ratingScaleTable(gettext("Facet measures"), facets,
      c(Facet = gettext("Facet"), Level = gettext("Level"), Estimate = gettext("Measure (logits)"),
        if (NROW(anchors)) c(LocationSource = gettext("Location source")),
        ModelSE = gettext("Model SE"),
        ObsCount = if (any(extreme)) gettext("Calibration ratings") else gettext("Ratings"),
        ObsAvg = if (any(extreme)) gettext("Calibration rating mean") else gettext("Observed mean"),
        FairM = gettext("Fair(M)"), fitCols), c(inputs, "fitStatistic"), 3)
    if (length(options$rater) && nzchar(options$rater))
      table$addFootnote(gettext("With higher scores indicating better performance, a rater at -1 logit is more lenient than a rater at zero under the same scoring conditions."))
    details[["facetMeasures"]] <- table
  }
  if (fit$model == "GPCM" && is.null(details[["criterionSlopes"]])) {
    table <- .ratingScaleTable(gettext("Discrimination by criterion"), fit$slopes,
      c(Level = gettext("Criterion"), Estimate = gettext("Discrimination"), ModelSE = gettext("Model SE")), inputs, 5)
    table$addFootnote(gettext("The geometric mean of the criterion discriminations is one. Larger values indicate a steeper change in adjacent-category log odds per logit of ability."))
    details[["criterionSlopes"]] <- table
  }
  showUnexpected <- isTRUE(options$unexpectedRatings) && is.null(jaspResults[["unexpected"]])
  if (is.null(details[["separation"]]) || showUnexpected) {
    diagnostics <- mfrmr::diagnose_mfrm(fit)
    if (is.null(details[["separation"]]))
      details[["separation"]] <- .ratingSeparationTable(fit, diagnostics, inputs,
        if (length(options$rater) && nzchar(options$rater)) decodeColNames(options$rater), labels)
    if (showUnexpected) {
      sourceRows <- calibration$sourceRows
      if (is.null(sourceRows))
        sourceRows <- .ratingScaleInput(dataset, options, decodeColNames)$source[fit$encoding$retained_rows]
      jaspResults[["unexpected"]] <- .ratingUnexpectedTable(fit, diagnostics,
        response,
        sourceRows, c(inputs, "unexpectedRatings"), labels)
    }
  }
  if (isTRUE(options$raterAgreement) && is.null(jaspResults[["agreement"]]))
    jaspResults[["agreement"]] <- .ratingAgreementTable(fit,
      if (length(options$rater) && nzchar(options$rater)) decodeColNames(options$rater),
      response,
      c(inputs, "raterAgreement"), labels)
  if (isTRUE(options$residualPca) && is.null(jaspResults[["pcaSummary"]]))
    .ratingResidualPca(jaspResults, fit, options$pcaGrouping, c(inputs, "residualPca", "pcaGrouping"), labels)
  types <- c(wrightMap = "wright", categoryCurves = "category_curves")
  titles <- c(wrightMap = gettext("Wright map"), categoryCurves = gettext("Category probability curves"))
  for (key in names(types)) {
    if (isTRUE(options[[key]]) && is.null(jaspResults[[key]])) {
      byCriterion <- key == "categoryCurves" && fit$model != "RSM"
      figure <- createJaspPlot(title = titles[[key]], width = 610, height = 420,
                               dependencies = c(inputs, key, if (byCriterion) focusOption), position = 40 + match(key, names(types)))
      jaspResults[[key]] <- figure
      figure$plotObject <- .ratingScalePlot(fit, types[[key]], wide, if (byCriterion) focus)
    }
  }
  .ratingSaveScores(jaspResults, dataset, options, inputs, persons)
}
