.ratingSeparationTable <- function(fit, diagnostics, deps, rater, labels = NULL) {
  data <- diagnostics$reliability
  data$Facet[1L] <- fit$encoding$person_col
  data$Facet <- .ratingLabels(data$Facet, labels)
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

.ratingUnexpectedTable <- function(fit, diagnostics, response, sourceRows, deps, labels = NULL) {
  rows <- diagnostics$unexpected
  enc <- fit$encoding
  ids <- unique(c(enc$person_col, response, enc$base_facets, enc$score_col))
  index <- match(rownames(rows), rownames(enc$retained_data))
  data <- enc$retained_data[index, ids, drop = FALSE]
  names(data) <- paste0("field", seq_along(ids))
  cols <- stats::setNames(.ratingLabels(ids, labels), names(data))
  data$source <- sourceRows[index]
  data$expected <- rows[[ncol(rows) - 1L]]
  data$residual <- rows[[ncol(rows)]]
  table <- .ratingScaleTable(gettext("Unexpected ratings"), data, c(source = gettext("Input row"),
    cols, expected = gettext("Expected rating"), residual = gettext("Standardized residual")), deps, 21)
  table$addFootnote(gettextf("Ratings with an absolute Pearson residual of at least 2: %d. Listed in descending order of absolute residual.", nrow(rows)))
  table
}

.ratingAgreementTable <- function(fit, rater, response, deps, labels = NULL) {
  title <- gettext("Exact agreement between raters")
  enc <- fit$encoding
  unit <- unique(c(enc$person_col, response, setdiff(enc$base_facets, rater)))
  if (!length(rater)) {
    reason <- gettext("Assign a Rater ID to compare ratings.")
  } else if (!length(response)) {
    reason <- gettext("Assign an essay or recording ID to match ratings of the same work.")
  } else {
    result <- tryCatch(mfrmr::interrater_agreement(fit, rater = rater, unit = unit,
      metric = "exact", model_expected = TRUE)$model_expected, error = identity)
    if (!inherits(result, "error")) {
      table <- .ratingScaleTable(title, result, c(ObservedExact = gettext("Observed proportion"),
        ExpectedExact = gettext("Model-expected proportion"), Units = gettext("Paired units"),
        ObservedPairs = gettext("Observed pairs"), Pairs = gettext("Usable pairs"),
        Status = gettext("Status")), deps, 22)
      table$addFootnote(gettextf("Ratings are paired within %s. Both proportions use the same usable rater pairs. The expectation assumes independent ratings conditional on the fitted person measure.", paste(.ratingLabels(unit, labels), collapse = ", ")))
      return(table)
    }
    reason <- gettext(conditionMessage(result))
  }
  .ratingScaleTable(title, data.frame(reason = reason), c(reason = gettext("Unavailable")), deps, 22)
}

.ratingBiasResults <- function(results, fit, options, wide, deps, sourceRows, response, labels) {
  need <- function(key) isTRUE(options[[key]]) && is.null(results[[key]])
  if (!any(vapply(c("raterCriterionBias", "biasHeatmap", "biasContrasts", "biasRatings"), need, logical(1))))
    return(invisible(NULL))
  title <- gettext("Rater-by-criterion bias")
  unavailable <- function(reason) {
    results[["raterCriterionBias"]] <- .ratingScaleTable(title, data.frame(reason = reason),
      c(reason = gettext("Unavailable")), deps, 24)
    invisible(NULL)
  }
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

  local <- mfrmr::estimate_bias(fit, facet_a = rater, facet_b = criterion,
                                method = "local", p_adjust = "holm")
  cells <- local$table
  if (!nrow(cells)) return(unavailable(gettext("No rater and criterion combination has usable ratings.")))
  if (length(unique(cells$LevelA)) < 2L || length(unique(cells$LevelB)) < 2L)
    return(unavailable(gettext("This comparison requires usable ratings from at least two raters and two criteria.")))
  if (need("raterCriterionBias"))
    results[["raterCriterionBias"]] <- .ratingBiasTable(title, cells, fit, deps, rater, criterion)
  if (need("biasHeatmap"))
    results[["biasHeatmap"]] <- .ratingBiasHeatmap(cells, c(deps, "biasHeatmap"))
  if (need("biasContrasts")) {
    # Table 14 holds the target (facet_a) fixed and varies the context (facet_b).
    raters <- !identical(options$biasDirection, "criteria")
    pairs <- if (raters) mfrmr::estimate_bias(fit, facet_a = criterion, facet_b = rater,
      method = "local", p_adjust = "holm")$pairwise else local$pairwise
    results[["biasContrasts"]] <- .ratingBiasContrasts(pairs, raters, c(deps, "biasContrasts", "biasDirection"))
  }
  if (need("biasRatings"))
    results[["biasRatings"]] <- .ratingBiasRatings(fit, cells, options, wide, rater, criterion,
      sourceRows, response, labels, c(deps, "biasRatings", "biasRaterLevel", "biasCriterionLevel", "biasWideLevel"))
}

.ratingBiasTable <- function(title, cells, fit, deps, rater, criterion) {
  enc <- fit$encoding
  d <- enc$retained_data
  # Use the same finite person measures as the original-ratings table.
  keep <- is.finite(fit$person$Estimate[enc$person0 + 1L])
  a <- unique(cells$LevelA)
  b <- unique(cells$LevelB)
  key <- function(x, y) (match(x, a) - 1) * length(b) + match(y, b)
  group <- match(key(d[[rater]][keep], d[[criterion]][keep]), key(cells$LevelA, cells$LevelB))
  uniqueIDs <- !duplicated(data.frame(group, person = enc$person0[keep]))
  cells$PersonCount <- tabulate(group[uniqueIDs], nrow(cells))
  cells$PersonCount[tabulate(group, nrow(cells)) != cells$ObsCount] <- NA_integer_
  columns <- c(LevelA = gettext("Rater"), LevelB = gettext("Criterion"),
    PersonCount = gettext("Distinct person IDs"), ObsCount = gettext("Usable ratings"),
    ObsExpAvg = gettext("Observed minus expected (points)"), BiasSize = gettext("Extra severity (logits)"),
    BiasSE = gettext("Conditional SE"), t = gettext("t"), df = gettext("df"), pValue = gettext("Unadjusted p"),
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
  table$addFootnote(gettext("Each row compares one rater on one criterion with the additive model. A negative observed minus expected difference means a lower rating than expected, in rubric points. Positive extra severity means stricter scoring, in logits."))
  table$addFootnote(gettextf("FACETS Table 13 uses the same sign for Bias = Difficulty and the opposite sign for Bias = Ability. Prob. is the unadjusted p. Holm adjustment covers %d tested combinations. Tests hold person and facet measures fixed.", cells$NTested[1L]))
  if (any(cells$PersonCount < cells$ObsCount, na.rm = TRUE))
    table$addFootnote(gettext("Some person IDs contribute more than one rating to a combination. Check scoring occasions and possible dependence before interpreting the p values."))
  if (anyNA(cells$PersonCount))
    table$addFootnote(gettext("A missing ID count means the input rows could not be matched to the local estimate."))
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

.ratingRangeNote <- function(bounds, observed, specified) {
  if (isTRUE(specified))
    return(gettextf("Specified rubric range: %1$d to %2$d. Observed minimum: %3$d. Observed maximum: %4$d.",
                    bounds[1L], bounds[2L], observed[1L], observed[2L]))
  gettextf("Range inferred from retained ratings: %1$d to %2$d. If the rubric extends beyond this range, enter its endpoints under Specify possible rating range.",
           bounds[1L], bounds[2L])
}

.ratingObservedRatings <- function(input, options) {
  data <- .ratingAuditData(input)
  fields <- c(input$person, input$facets, input$score)
  used <- stats::complete.cases(data[fields])
  data <- data[used, , drop = FALSE]
  score <- data[[input$score]]
  if (!length(score))
    return(gettext("No ratings have both a score and all required model IDs."))
  observed <- range(score)
  bounds <- if (isTRUE(options$specifyRange)) c(options$ratingMin, options$ratingMax) else observed
  if (observed[1L] < bounds[1L] || observed[2L] > bounds[2L] ||
      (isTRUE(options$specifyRange) && bounds[1L] >= bounds[2L]))
    return(gettext("Check the minimum and maximum against the observed scores."))

  list(data = data, score = score, observed = observed, bounds = bounds, source = input$source[used])
}

.ratingCountMatrix <- function(id, score, categories) {
  table(as.character(id), factor(score, levels = categories))
}

.ratingCountTables <- function(input, options, deps, ratings = .ratingObservedRatings(input, options)) {
  title <- gettext("Observed rating counts")
  if (is.character(ratings))
    return(createJaspHtml(title = title, text = ratings, dependencies = deps, position = 22))
  data <- ratings$data
  score <- ratings$score
  observed <- ratings$observed
  bounds <- ratings$bounds
  # For a wide rubric use one row per observed ID/score pair to keep the result readable.
  long <- diff(as.double(bounds)) + 1 > 20
  categories <- if (long) sort(unique(score)) else seq.int(bounds[1L], bounds[2L])
  result <- createJaspContainer(title = title, dependencies = deps, position = 22)
  for (role in c("person", if (length(input$rater)) "rater")) {
    id <- data[[input[[role]]]]
    person <- role == "person"
    idTitle <- if (person) gettext("Person") else gettext("Rater")
    tableTitle <- if (person) gettext("Ratings received by person") else gettext("Ratings given by rater")
    if (long) {
      rows <- stats::aggregate(list(count = rep.int(1L, length(score))), list(id = id, score = score), sum)
      columns <- c(id = idTitle, score = gettext("Score"), count = gettext("Ratings"))
      footnote <- gettext("Only observed ID and score combinations are listed. All other counts are zero.")
    } else {
      counts <- .ratingCountMatrix(id, score, categories)
      keys <- paste0("category", seq_along(categories))
      rows <- data.frame(id = rownames(counts), total = as.integer(rowSums(counts)))
      rows[keys] <- as.data.frame.matrix(counts)
      columns <- c(id = idTitle, total = gettext("Ratings"), stats::setNames(as.character(categories), keys))
      footnote <- gettext("Each score column gives a count. Zero means this ID had no retained ratings with that score. Totals include ratings at the endpoints.")
    }
    tab <- .ratingScaleTable(tableTitle, rows, columns, deps, if (person) 1 else 2)
    tab$addFootnote(.ratingRangeNote(bounds, observed, options$specifyRange))
    tab$addFootnote(footnote)
    result[[role]] <- tab
  }
  result
}

.ratingCategoryTable <- function(fit, wide, deps, labels = NULL) {
  groups <- fit$encoding$base_facets
  if (wide) groups <- utils::tail(groups, 1L)
  data <- .ratingCategories(fit, groups)
  data$facet <- .ratingLabels(data$facet, labels)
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
