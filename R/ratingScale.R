.ratingScaleFit <- function(dataset, options, decode = identity, input = .ratingScaleInput(dataset, options, decode)) {
  minScore <- if (isTRUE(options$specifyRange)) options$ratingMin
  maxScore <- if (isTRUE(options$specifyRange)) options$ratingMax
  notes <- character()
  fit <- tryCatch(withCallingHandlers(
    mfrmr::fit_mfrm(input$data, person = input$person, facets = input$facets, score = input$score,
                    model = "RSM", method = "MML", rating_min = minScore, rating_max = maxScore),
    warning = function(w) {
      notes <<- c(notes, conditionMessage(w))
      invokeRestart("muffleWarning")
    }), error = function(e) .quitAnalysis(conditionMessage(e)))
  list(fit = fit, warnings = unique(notes))
}

.ratingScaleTable <- function(title, data, columns, dependencies, position, intervalTitle = NULL) {
  table <- createJaspTable(title = title, dependencies = dependencies, position = position)
  for (key in names(columns)) {
    type <- if (is.integer(data[[key]])) "integer" else if (is.numeric(data[[key]])) "number" else "string"
    table$addColumnInfo(name = key, title = columns[[key]], type = type,
                        overtitle = if (key %in% c("Lower", "Upper")) intervalTitle)
  }
  # Translate engine status values only; facet levels and other user data are labels.
  for (key in intersect(names(columns), c("GStatus", "PhiStatus", "Status", "Uncertainty")))
    data[[key]] <- gettext(data[[key]])
  table$setData(data[names(columns)])
  table
}

ratingScaleInternal <- function(jaspResults, dataset, options) {
  wide <- identical(options$layout, "wide")
  selection <- c("layout", "person", "facets", "rater", "responseId", if (wide) "criteria" else "score")
  inputs <- c(selection, "specifyRange", "ratingMin", "ratingMax", "inspectOnly")
  scores <- if (wide) unlist(options$criteria) else options$score
  if (!length(options$person) || !nzchar(options$person) ||
      (!wide && !any(nzchar(c(options$rater, unlist(options$facets))))) ||
      !length(scores) || !all(nzchar(scores))) {
    jaspResults[["instructions"]] <- createJaspHtml(
      text = if (wide) gettext("Assign a person ID and the criterion score columns.")
             else gettext("Assign a person ID, a rater or other facet, and a rating."),
      dependencies = selection)
    return()
  }
  input <- NULL
  if ((wide || isTRUE(options$showAssignment) || isTRUE(options$inspectOnly)) && is.null(jaspResults[["scoringSheet"]])) {
    input <- .ratingScaleInput(dataset, options, decodeColNames)
    .ratingScaleShowAudit(jaspResults, input, options, c(inputs, "showAssignment"))
  }
  if (isTRUE(options$inspectOnly))
    return()
  if (is.null(jaspResults[["calibration"]]))
    jaspResults[["calibration"]] <- createJaspState(
      .ratingScaleFit(dataset, options, input = if (is.null(input)) .ratingScaleInput(dataset, options, decodeColNames) else input),
      dependencies = inputs)
  calibration <- jaspResults[["calibration"]]$object
  fit <- calibration$fit
  persons <- as.data.frame(fit, component = "person")

  if (is.null(jaspResults[["overview"]])) {
    overview <- data.frame(ratings = fit$n_obs, persons = fit$n_person, minimum = fit$rating_min,
      maximum = fit$rating_max, subsets = fit$connectivity$n_subsets, zero = sum(persons$ExtremeFlag == -1L),
      perfect = sum(persons$ExtremeFlag == 1L), converged = if (fit$converged) gettext("Yes") else gettext("No"),
      readiness = if (fit$readiness$ready) gettext("Ready") else gettext("Review required"))
    table <- .ratingScaleTable(gettext("Model summary"), overview, c(ratings = gettext("Ratings"),
      persons = gettext("Persons"), minimum = gettext("Minimum category"), maximum = gettext("Maximum category"),
      subsets = gettext("Connected subsets"), zero = gettext("All minimum"), perfect = gettext("All maximum"),
      converged = gettext("Converged"), readiness = gettext("Inference")), inputs, 1)
    for (note in calibration$warnings)
      table$addFootnote(note)
    if (!fit$readiness$ready)
      table$addFootnote(gettextf("Measures and plots withheld: %s.", paste(fit$readiness$reason_codes, collapse = ", ")))
    jaspResults[["overview"]] <- table
  }
  if (isTRUE(options$compareRaters) && is.null(jaspResults[["panelContrast"]]))
    .ratingPanelTable(jaspResults, fit, options, inputs)
  if (!fit$readiness$ready)
    return()
  if (isTRUE(options$fairAverage) && is.null(jaspResults[["fairScores"]]))
    .ratingFairTable(jaspResults, fit, persons, options, inputs)

  if (is.null(jaspResults[["personMeasures"]])) {
    jaspResults[["personMeasures"]] <- .ratingScaleTable(gettext("Person measures"), persons,
      c(Person = gettext("Person"), EAP = gettext("EAP (logits)"), PosteriorSD = gettext("Posterior SD"),
        ObsCount = gettext("Ratings")), inputs, 2)
  }
  if (is.null(jaspResults[["facetMeasures"]])) {
    facets <- as.data.frame(fit, component = "facets")
    jaspResults[["facetMeasures"]] <- .ratingScaleTable(gettext("Facet measures"), facets,
      c(Facet = gettext("Facet"), Level = gettext("Level"), Estimate = gettext("Measure (logits)"),
        ModelSE = gettext("Model SE"), ObsCount = gettext("Ratings")), inputs, 3)
  }
  if (is.null(jaspResults[["thresholds"]])) {
    steps <- as.data.frame(fit, component = "steps")
    jaspResults[["thresholds"]] <- .ratingScaleTable(gettext("Common category thresholds"), steps,
      c(FromCategory = gettext("From"), ToCategory = gettext("To"), Estimate = gettext("Threshold (logits)"),
        ModelSE = gettext("Model SE")), inputs, 4)
  }
  if (isTRUE(options$residualPca) && is.null(jaspResults[["pcaSummary"]]))
    .ratingResidualPca(jaspResults, fit, options$pcaGrouping, c(inputs, "residualPca", "pcaGrouping"))
  types <- c(wrightMap = "wright", categoryCurves = "category_curves")
  titles <- c(wrightMap = gettext("Wright map"), categoryCurves = gettext("Category probability curves"))
  for (key in names(types)) {
    if (isTRUE(options[[key]]) && is.null(jaspResults[[key]])) {
      figure <- createJaspPlot(title = titles[[key]], width = 610, height = 420,
                               dependencies = c(inputs, key), position = 4 + match(key, names(types)))
      jaspResults[[key]] <- figure
      figure$plotObject <- plot(fit, type = types[[key]])
    }
  }
}
