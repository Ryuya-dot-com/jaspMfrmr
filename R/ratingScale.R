.ratingScaleFit <- function(dataset, options, decode = identity) {
  facets <- unlist(options$facets, use.names = FALSE)
  roles <- c(options$person, facets, options$score)
  if (anyDuplicated(roles) || !all(roles %in% names(dataset)))
    .quitAnalysis(gettext("Assign a different data column to each role."))

  ratings <- dataset[[options$score]]
  if (is.factor(ratings))
    ratings <- as.character(ratings)
  values <- suppressWarnings(as.numeric(ratings))
  if (any(!is.na(ratings) & (!is.finite(values) | values != trunc(values))))
    .quitAnalysis(gettext("Ratings must be integer scores. Use numeric category labels for an ordinal column."))

  data <- dataset[roles]
  data[[options$score]] <- values
  labels <- stats::setNames(decode(roles), roles)
  names(data) <- unname(labels)
  minScore <- if (isTRUE(options$specifyRange)) options$ratingMin
  maxScore <- if (isTRUE(options$specifyRange)) options$ratingMax
  notes <- character()
  fit <- tryCatch(withCallingHandlers(
    mfrmr::fit_mfrm(data, person = unname(labels[options$person]), facets = unname(labels[facets]),
                    score = unname(labels[options$score]),
                    model = "RSM", method = "MML", rating_min = minScore, rating_max = maxScore),
    warning = function(w) {
      notes <<- c(notes, conditionMessage(w))
      invokeRestart("muffleWarning")
    }), error = function(e) .quitAnalysis(conditionMessage(e)))
  list(fit = fit, warnings = unique(notes))
}

.ratingScaleTable <- function(title, data, columns, dependencies, position) {
  table <- createJaspTable(title = title, dependencies = dependencies, position = position)
  for (key in names(columns)) {
    type <- if (is.integer(data[[key]])) "integer" else if (is.numeric(data[[key]])) "number" else "string"
    table$addColumnInfo(name = key, title = columns[[key]], type = type)
  }
  table$setData(data[names(columns)])
  table
}

ratingScaleInternal <- function(jaspResults, dataset, options) {
  inputs <- c("person", "facets", "score", "specifyRange", "ratingMin", "ratingMax")
  if (!length(options$person) || !nzchar(options$person) ||
      !length(unlist(options$facets)) || !all(nzchar(unlist(options$facets))) ||
      !length(options$score) || !nzchar(options$score)) {
    jaspResults[["instructions"]] <- createJaspHtml(
      text = gettext("Assign a person ID, one or more facets, and a rating to fit the model."),
      dependencies = c("person", "facets", "score"))
    return()
  }
  if (is.null(jaspResults[["calibration"]]))
    jaspResults[["calibration"]] <- createJaspState(.ratingScaleFit(dataset, options, decodeColNames), dependencies = inputs)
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
  if (!fit$readiness$ready)
    return()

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
