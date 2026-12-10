.ratingScaleInput <- function(dataset, options, decode = identity, integerScores = TRUE) {
  wide <- identical(options$layout, "wide")
  person <- options$person
  rater <- options$rater[nzchar(options$rater)]
  response <- options$responseId[nzchar(options$responseId)]
  facets <- c(rater, unlist(options$facets, use.names = FALSE))
  ratings <- if (wide) unlist(options$criteria, use.names = FALSE) else options$score
  roles <- c(person, facets, response, ratings)
  if (anyDuplicated(roles) || !all(roles %in% names(dataset)))
    .quitAnalysis(gettext("Assign a different data column to each role."))

  labels <- stats::setNames(decode(roles), roles)
  decoded <- function(x) unname(labels[x])
  values <- lapply(ratings, function(key) {
    raw <- dataset[[key]]
    if (is.factor(raw)) raw <- as.character(raw)
    if (is.character(raw)) raw[!nzchar(trimws(raw))] <- NA_character_
    number <- suppressWarnings(as.numeric(raw))
    # Desktop represents an empty scale cell as NaN; the engine expects NA.
    number[is.na(raw)] <- NA_real_
    invalid <- !is.finite(number)
    if (integerScores) invalid <- invalid | number != trunc(number) | abs(number) > .Machine$integer.max
    bad <- which(!is.na(raw) & invalid)
    if (length(bad)) {
      message <- if (integerScores) gettext("Ratings must be integer scores.") else gettext("Scores must be finite numbers.")
      .quitAnalysis(gettextf("%1$s Check column '%2$s', input row %3$d.", message, decoded(key), bad[1L]))
    }
    number
  })
  n <- nrow(dataset)
  source <- rep(seq_len(n), each = length(ratings))
  ids <- c(person, facets, response)
  data <- as.data.frame(dataset)[source, ids, drop = FALSE]
  names(data) <- decoded(ids)
  if (length(response)) {
    id <- trimws(as.character(data[[decoded(response)]]))
    id[!nzchar(id)] <- NA_character_
    data[[decoded(response)]] <- id
  }
  person <- decoded(person)
  facets <- decoded(facets)
  if (wide) {
    # Preserve original ID names, even if the scoring sheet already uses "Criterion" or "Score".
    generated <- utils::tail(make.unique(c(names(data), "Criterion", "Score")), 2L)
    data[[generated[1L]]] <- rep(decoded(ratings), times = n)
    facets <- c(facets, generated[1L])
    score <- generated[2L]
  } else score <- decoded(ratings)
  data[[score]] <- as.vector(t(do.call(cbind, values)))
  rownames(data) <- NULL
  list(data = data, source = source, person = person, facets = facets, rater = decoded(rater),
       response = decoded(response), score = score, n = n)
}

.ratingScaleAudit <- function(input, raterParent = NULL, details = TRUE) {
  data <- input$data
  ids <- c(input$person, input$facets)
  for (key in c(ids, input$response)) {
    x <- trimws(as.character(data[[key]]))
    x[!nzchar(x)] <- NA_character_
    data[[key]] <- x
  }
  missingID <- !stats::complete.cases(data[ids])
  missingScore <- is.na(data[[input$score]])
  used <- !(missingID | missingScore)
  status <- rep(gettext("Used"), nrow(data))
  status[missingID] <- gettext("Missing model ID")
  status[missingScore] <- gettext("Missing rating")
  status[missingID & missingScore] <- gettext("Missing model ID and rating")

  valid <- data[used, , drop = FALSE]
  person <- valid[[input$person]]
  rater <- if (length(input$rater)) valid[[input$rater]]
  if (length(raterParent))
    rater <- paste(encodeString(rater, quote = '"'), gettext("within"), encodeString(valid[[raterParent]], quote = '"'))
  performance <- rep(NA_character_, nrow(valid))
  repeats <- rep(FALSE, nrow(data))
  if (length(input$response)) {
    resp <- valid[[input$response]]
    # Integer pairs keep reused performance labels distinct across persons.
    known <- !is.na(resp)
    performance[known] <- paste(match(person[known], unique(person)), match(resp[known], unique(resp)))
    keys <- valid[c(ids, input$response)]
    repeats[used] <- known & (duplicated(keys) | duplicated(keys, fromLast = TRUE))
  }
  summary <- data.frame(inputRows = input$n, cells = nrow(data), used = sum(used), omitted = sum(!used),
    missingRatingOnly = sum(missingScore & !missingID), missingIDOnly = sum(missingID & !missingScore),
    missingBoth = sum(missingID & missingScore), persons = length(unique(person)),
    performances = if (length(input$response) && !anyNA(performance)) length(unique(performance)) else NA_integer_,
    raters = if (length(input$rater)) length(unique(rater)) else NA_integer_)

  if (!details) return(list(summary = summary))

  overlap <- NULL
  coRated <- NULL
  if (length(unique(rater)) >= 2L) {
    persons <- split(person, rater)
    performances <- split(performance, rater)
    pairs <- utils::combn(names(persons), 2L)
    shared <- function(first, second) length(intersect(first, second))
    overlap <- data.frame(first = pairs[1L, ], second = pairs[2L, ],
      persons = mapply(shared, persons[pairs[1L, ]], persons[pairs[2L, ]], USE.NAMES = FALSE),
      performances = mapply(function(a, b) {
        if (anyNA(a) || anyNA(b)) return(NA_integer_)
        shared(a, b)
      }, performances[pairs[1L, ]], performances[pairs[2L, ]], USE.NAMES = FALSE))
    if (length(input$response)) {
      memberships <- unique(data.frame(key = performance, person = person,
        performance = valid[[input$response]], rater = rater))
      groups <- split(memberships, memberships$key)
      sharedGroups <- Filter(function(x) nrow(x) > 1L, groups)
      if (length(sharedGroups)) coRated <- do.call(rbind, lapply(sharedGroups, function(x)
        data.frame(person = x$person[1L], performance = x$performance[1L], count = nrow(x),
                   raters = paste(sort(x$rater), collapse = ", "))))
    }
  }

  # Column keys belong to JASP; display labels come from the user's scoring sheet.
  fields <- data[c(input$person, input$response, input$facets, input$score)]
  fieldLabels <- names(fields)
  names(fields) <- paste0("field", seq_along(fields))
  status[repeats] <- gettext("Used (repeated cell)")
  trace <- data.frame(source = input$source, fields, status = status, check.names = FALSE)
  columns <- c(source = gettext("Input row"), stats::setNames(fieldLabels, names(fields)), status = gettext("Use"))
  list(summary = summary, overlap = overlap, coRated = coRated, columns = columns,
       preview = utils::head(trace, 12L), issues = trace[!used | repeats, , drop = FALSE])
}

.ratingScaleShowAudit <- function(jaspResults, input, options, deps, raterParent = NULL, details = TRUE) {
  audit <- .ratingScaleAudit(input, raterParent, details)
  audit$summary$performances <- .ratingPerformanceCount(audit$summary$performances, input$response)
  summary <- .ratingScaleTable(gettext("Scoring sheet"), audit$summary,
    c(inputRows = gettext("Input rows"), cells = gettext("Rating cells"), used = gettext("Used"),
      omitted = gettext("Omitted"), missingRatingOnly = gettext("Missing rating only"),
      missingIDOnly = gettext("Missing model ID only"), missingBoth = gettext("Both missing"),
      persons = gettext("Persons"), performances = gettext("Performances"), raters = gettext("Raters")), deps, 1)
  summary$addFootnote(gettext("Counts use the active data rows. A performance is identified within person. Missing performance IDs leave the total unknown and do not exclude a rating."))
  jaspResults[["scoringSheet"]] <- summary
  if (!details) return(invisible(NULL))
  rows <- createJaspContainer(title = gettext("Input row details"), dependencies = deps,
                              position = 25, initCollapsed = !isTRUE(options$inspectOnly))
  rows[["inputPreview"]] <- .ratingScaleTable(gettext("Rating rows (first 12)"), audit$preview,
                                              audit$columns, deps, 1)
  jaspResults[["inputDetails"]] <- rows
  if (!is.null(audit$overlap)) {
    audit$overlap$performances <- .ratingPerformanceCount(audit$overlap$performances, input$response)
    table <- .ratingScaleTable(gettext("Rater overlap"), audit$overlap, c(first = gettext("Rater A"),
      second = gettext("Rater B"), persons = gettext("Shared persons"),
      performances = gettext("Shared performances")), deps, 9)
    table$addFootnote(gettext("Counts use distinct IDs among usable ratings. Zero means no direct overlap. Shared performances are unknown when either rater lacks a performance ID."))
    jaspResults[["raterOverlap"]] <- table
  }
  if (!is.null(audit$coRated))
    jaspResults[["sharedPerformances"]] <- .ratingScaleTable(gettext("Performances scored by multiple raters"),
      audit$coRated, c(person = gettext("Person"), performance = gettext("Performance"),
      count = gettext("Number of raters"), raters = gettext("Raters")), deps, 10)
  if (nrow(audit$issues)) {
    table <- .ratingScaleTable(gettext("Omitted ratings and repeated entries"),
                               audit$issues, audit$columns, deps, 11)
    table$addFootnote(gettext("Repeated entries with the same performance and model facet levels are retained. Input row numbers follow the active data order."))
    jaspResults[["ratingIssues"]] <- table
  }
  if (isTRUE(options$inspectOnly) && audit$summary$used > 0) {
    connectivity <- tryCatch(mfrmr::check_mfrm_connectivity(input$data, person = input$person,
      facets = input$facets, score = input$score,
      rater_facet = if (length(input$rater)) input$rater,
      rating_min = if (isTRUE(options$specifyRange)) options$ratingMin,
      rating_max = if (isTRUE(options$specifyRange)) options$ratingMax),
      error = function(e) e)
    if (inherits(connectivity, "error")) summary$addFootnote(conditionMessage(connectivity))
    else {
      summary$addFootnote(gettextf("Connected subsets across all model facets: %d.", connectivity$n_subsets))
      if (length(input$rater) && !is.null(connectivity$rater_linkage$n_components))
        summary$addFootnote(gettextf("Connected subsets using shared persons and raters only: %d.",
                                    connectivity$rater_linkage$n_components))
    }
  }
}
