.ratingSeparationTable <- function(fit, diagnostics, deps, rater) {
  data <- diagnostics$reliability
  data$Facet[1L] <- fit$encoding$person_col
  table <- .ratingScaleTable(gettext("Separation and reliability"), data,
    c(Facet = gettext("Facet"), N = gettext("Levels"), ModelSeparation = gettext("Model separation"),
      ModelReliability = gettext("Model reliability"), RealSeparation = gettext("Real separation"),
      RealReliability = gettext("Real reliability")), deps, 4)
  if (length(rater) && rater %in% data$Facet)
    table$addFootnote(gettext("For raters, higher reliability means their severity differences are easier to distinguish."),
                      colNames = c("ModelReliability", "RealReliability"), rowNames = rownames(data)[match(rater, data$Facet)])
  table$addFootnote(if (identical(fit$method, "JML")) gettext("JML separation uses the sample variance of finite measures corrected for mean squared measurement error. Real indices use fit-inflated standard errors.") else
    gettext("Person separation uses the variance of EAP scores and mean squared posterior SD. Facet separation uses the spread of measures after subtracting mean squared SE. Real indices use fit-inflated SEs."))
  table
}

.ratingUnexpectedTable <- function(fit, diagnostics, response, sourceRows, deps) {
  rows <- diagnostics$unexpected
  enc <- fit$encoding
  ids <- unique(c(enc$person_col, response, enc$base_facets, enc$score_col))
  index <- match(rownames(rows), rownames(enc$retained_data))
  data <- enc$retained_data[index, ids, drop = FALSE]
  names(data) <- paste0("field", seq_along(ids))
  cols <- stats::setNames(ids, names(data))
  data$source <- sourceRows[index]
  data$expected <- rows[[ncol(rows) - 1L]]
  data$residual <- rows[[ncol(rows)]]
  table <- .ratingScaleTable(gettext("Unexpected ratings"), data, c(source = gettext("Input row"),
    cols, expected = gettext("Expected rating"), residual = gettext("Standardized residual")), deps, 21)
  table$addFootnote(gettextf("Ratings with an absolute Pearson residual of at least 2: %d. Listed in descending order of absolute residual.", nrow(rows)))
  table
}

.ratingAgreementTable <- function(fit, rater, response, deps) {
  title <- gettext("Exact agreement between raters")
  enc <- fit$encoding
  unit <- unique(c(enc$person_col, response, setdiff(enc$base_facets, rater)))
  if (!length(rater)) {
    reason <- gettext("Assign a Rater ID to compare ratings.")
  } else if (!length(response)) {
    reason <- gettext("Assign a Performance ID to identify ratings of the same work.")
  } else {
    result <- tryCatch(mfrmr::interrater_agreement(fit, rater = rater, unit = unit,
      metric = "exact", model_expected = TRUE)$model_expected, error = identity)
    if (!inherits(result, "error")) {
      table <- .ratingScaleTable(title, result, c(ObservedExact = gettext("Observed proportion"),
        ExpectedExact = gettext("Model-expected proportion"), Units = gettext("Paired units"),
        ObservedPairs = gettext("Observed pairs"), Pairs = gettext("Usable pairs"),
        Status = gettext("Status")), deps, 22)
      table$addFootnote(gettextf("Ratings are paired within %s. Both proportions use the same usable rater pairs. The expectation assumes independent ratings conditional on the fitted person measure.", paste(unit, collapse = ", ")))
      return(table)
    }
    reason <- gettext(conditionMessage(result))
  }
  .ratingScaleTable(title, data.frame(reason = reason), c(reason = gettext("Unavailable")), deps, 22)
}

.ratingBiasTable <- function(fit, options, wide, deps) {
  title <- gettext("Rater-by-criterion bias")
  unavailable <- function(reason) .ratingScaleTable(title, data.frame(reason = reason),
    c(reason = gettext("Unavailable")), deps, 24)
  if (!length(options$rater) || !nzchar(options$rater))
    return(unavailable(gettext("Assign a Rater ID to examine rater-by-criterion bias.")))
  rater <- decodeColNames(options$rater)
  facets <- fit$encoding$base_facets
  criterion <- if (wide) utils::tail(facets, 1L) else if (length(options$biasCriterion) && nzchar(options$biasCriterion))
    decodeColNames(options$biasCriterion)
  if (!length(criterion) || !criterion %in% setdiff(facets, rater))
    return(unavailable(gettext("Assign the criterion to Other facets, then select it for this table.")))
  if (!fit$readiness$ready)
    return(unavailable(paste(.ratingStatus(fit$readiness$reason_codes), collapse = "; ")))

  cells <- mfrmr::estimate_bias(fit, facet_a = rater, facet_b = criterion,
                                method = "local", p_adjust = "holm")$table
  if (!nrow(cells)) return(unavailable(gettext("No rater and criterion combination has usable ratings.")))
  if (length(unique(cells$LevelA)) < 2L || length(unique(cells$LevelB)) < 2L)
    return(unavailable(gettext("This comparison requires usable ratings from at least two raters and two criteria.")))
  columns <- c(LevelA = gettext("Rater"), LevelB = gettext("Criterion"), ObsCount = gettext("Usable ratings"),
    ObsExpAvg = gettext("Observed minus expected (points)"), BiasSize = gettext("Extra severity (logits)"),
    BiasSE = gettext("Conditional SE"), t = gettext("t"), df = gettext("df"), pValue = gettext("p"),
    pAdj = gettext("Holm-adjusted p"))
  boundary <- cells$ObsScore == cells$ObsCount * fit$rating_min | cells$ObsScore == cells$ObsCount * fit$rating_max
  if (any(boundary) || any(!is.finite(cells$pValue))) {
    cells$note <- vapply(seq_len(nrow(cells)), function(i) {
      notes <- c(if (boundary[i]) gettext("Extreme cell total adjusted"),
        if (!is.finite(cells$BiasSize[i])) gettext("Local estimate unavailable"),
        if (!is.finite(cells$pValue[i])) gettext("Cell test unavailable"))
      paste(notes, collapse = "; ")
    }, character(1))
    columns <- c(columns, note = gettext("Cell note"))
  }
  table <- .ratingScaleTable(title, cells, columns, deps, 24)
  table$addFootnote(gettext("Positive extra severity means the rater scored this criterion lower than the additive model expected. The observed minus expected column uses the original rating scale."))
  table$addFootnote(gettext("The local tests hold person and facet measures fixed. Holm adjustment applies across the tested rater-by-criterion cells. Only combinations with usable ratings are shown."))
  if (any(boundary))
    table$addFootnote(gettext("For a cell with only minimum or maximum ratings, the local fit moves its total 0.3 points towards the interior. The observed score difference uses the original ratings."))
  table
}

.ratingCategories <- function(fit, groups) {
  enc <- fit$encoding
  data <- enc$retained_data
  categories <- seq.int(fit$rating_min, fit$rating_max)
  score <- factor(data[[enc$score_col]], levels = categories)
  measure <- fit$person$Estimate[enc$person0 + 1L]
  measure[!is.finite(measure)] <- NA_real_
  if (!fit$readiness$ready) measure[] <- NA_real_
  summarize <- function(group, facet) {
    level <- factor(group)
    counts <- table(score, level)
    means <- tapply(measure, list(score, level), mean, na.rm = TRUE)
    means[is.nan(means)] <- NA_real_
    data.frame(facet = facet, level = rep(levels(level), each = length(categories)),
      category = categories, count = as.integer(counts), mean = as.numeric(means))
  }
  do.call(rbind, lapply(groups, function(key) summarize(data[[key]], key)))
}

.ratingCategoryTable <- function(fit, wide, deps) {
  groups <- fit$encoding$base_facets
  if (wide) groups <- utils::tail(groups, 1L)
  data <- .ratingCategories(fit, groups)
  table <- .ratingScaleTable(gettext("Use of rating categories"), data,
    c(facet = gettext("Facet"), level = gettext("Level"), category = gettext("Category"),
      count = gettext("Ratings"), mean = if (identical(fit$method, "JML")) gettext("Mean finite JML measure (logits)") else gettext("Mean person EAP (logits)")), deps, 23)
  table$addFootnote(gettext("Each mean weights the person measure once per retained rating in the category. A zero count marks an unused rubric category."))
  table
}

.ratingSaveScores <- function(jaspResults, dataset, options, inputs, persons = NULL) {
  if (!isTRUE(options$saveScores)) return()
  fields <- c(eapColumn = "EAP", jmlColumn = "Estimate", fairColumn = "FairM")
  inactive <- if (identical(options$estimationMethod, "JML")) "eapColumn" else "jmlColumn"
  keys <- names(fields)[vapply(names(fields), function(key) {
    name <- options[[key]]
    length(name) == 1L && nzchar(name) && is.null(jaspResults[[key]])
  }, logical(1))]
  if (!length(keys)) return()
  # Creating a JASP column changes the column-name encoder. Resolve inputs first.
  columnNames <- vapply(keys, function(key) decodeColNames(options[[key]]), character(1))
  if (!is.null(persons)) index <- match(trimws(as.character(dataset[[options$person]])), persons$Person)
  for (key in keys) {
    scores <- if (is.null(persons) || key == inactive) rep(NA_real_, nrow(dataset)) else persons[[fields[[key]]]][index]
    column <- createJaspColumn(columnName = columnNames[[key]], dependencies = c(inputs, "saveScores", key))
    jaspResults[[key]] <- column
    column$setScale(scores)
  }
}
