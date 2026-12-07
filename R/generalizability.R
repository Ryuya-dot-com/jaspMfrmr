.gStudyScores <- function(input, wide) {
  data <- input$data
  id <- function(key) {
    x <- trimws(as.character(data[[key]]))
    x[!nzchar(x)] <- NA_character_
    x
  }
  ids <- data.frame(Person = id(input$person), Rater = id(input$rater), Task = id(input$facets[2L]))
  criterion <- if (wide) as.character(data[[input$facets[3L]]]) else id(input$facets[3L])
  if (anyNA(criterion))
    .quitAnalysis(gettext("Each score row needs a criterion ID to construct the fixed composite."))
  labels <- if (wide) unique(criterion) else sort(unique(criterion), method = "radix")
  if (!length(labels)) .quitAnalysis(gettext("The scoring sheet contains no criterion scores."))
  if (wide) {
    group <- input$source
  } else {
    keys <- ids
    if (length(input$response)) {
      keys$Performance <- id(input$response)
      if (anyNA(keys$Performance))
        .quitAnalysis(gettext("Fill the assigned performance ID for every long-format row, or remove that assignment if person, rater and task identify each scoring occasion."))
    }
    # Integer codes preserve arbitrary ID strings, including embedded separators.
    keys <- lapply(keys, function(x) match(x, unique(x)))
    group <- do.call(paste, c(keys, sep = ":"))
    if (anyDuplicated(data.frame(group = group, criterion = criterion)))
      .quitAnalysis(gettext("A scoring occasion contains repeated rows for a criterion. Use a performance ID that distinguishes occasions or provide separate wide-format rows."))
  }
  first <- !duplicated(group)
  keys <- paste0("score", seq_along(labels))
  scores <- matrix(NA_real_, sum(first), length(labels), dimnames = list(NULL, keys))
  scores[cbind(match(group, group[first]), match(criterion, labels))] <- data[[input$score]]
  rows <- cbind(ids[first, , drop = FALSE], as.data.frame(scores))
  list(data = rows, keys = keys, labels = labels)
}

.gStudyFit <- function(scores, options) {
  labels <- scores$labels
  w <- rep(1 / length(labels), length(labels))
  if (isTRUE(options$customWeights)) {
    cells <- options$weightCells
    if (!length(cells) || !nzchar(trimws(cells)))
      stop(gettext("Paste the Criterion and Weight columns for every fixed criterion."), call. = FALSE)
    weights <- .ratingWeightCells(cells)
    if (length(names(weights)) != 2L || !setequal(names(weights), c("Criterion", "Weight")) ||
        anyDuplicated(weights$Criterion) || !setequal(weights$Criterion, labels))
      stop(gettext("Supply each fixed criterion once under the Criterion and Weight headers."), call. = FALSE)
    w <- weights$Weight[match(labels, weights$Criterion)]
    if (any(!is.finite(w)) || any(w <= 0))
      stop(gettext("Weights for the selected fixed criteria must be finite and positive."), call. = FALSE)
  }
  complete <- stats::complete.cases(scores$data)
  fit <- tryCatch(mfrmr::mfrm_g_study(scores$data[complete, , drop = FALSE],
    person = "Person", facets = c("Rater", "Task"), scores = scores$keys,
    weights = stats::setNames(w, scores$keys), method = "urgenova",
    nesting = if (identical(options$design, "nested")) c(Rater = "Task"),
    d_study_grid = data.frame(Rater = 1L, Task = 1L)), error = conditionMessage)
  list(fit = fit, weights = data.frame(criterion = labels, weight = w),
       used = sum(complete), omitted = sum(!complete))
}

generalizabilityInternal <- function(jaspResults, dataset, options) {
  wide <- identical(options$layout, "wide")
  nested <- identical(options$design, "nested")
  selection <- c("layout", "person", "rater", "task", "responseId", if (wide) "criteria" else c("criterion", "score"))
  deps <- c(selection, "design", "customWeights", "weightCells")
  plans <- c(deps, "ratersA", "tasksA", "ratersB", "tasksB")
  required <- if (wide) unlist(options$criteria) else c(options$criterion, options$score)
  if (length(c(options$person, options$rater, options$task)) != 3L ||
      !all(nzchar(c(options$person, options$rater, options$task))) || !length(required) || !all(nzchar(required))) {
    jaspResults[["instructions"]] <- createJaspHtml(text = gettext("Assign person, rater, task and fixed criterion scores."), dependencies = selection)
    return()
  }
  audit <- isTRUE(options$showAssignment) && is.null(jaspResults[["scoringSheet"]])
  if (audit || is.null(jaspResults[["gState"]])) {
    io <- options
    io$facets <- c(options$task, if (!wide) options$criterion)
    input <- .ratingScaleInput(dataset, io, decodeColNames, integerScores = FALSE)
    if (audit) .ratingScaleShowAudit(jaspResults, input, io, c(selection, "design", "showAssignment"),
                                   raterParent = if (nested) input$facets[2L])
    if (is.null(jaspResults[["gState"]])) {
      bundle <- tryCatch(.gStudyFit(.gStudyScores(input, wide), options), error = function(e) .quitAnalysis(conditionMessage(e)))
      jaspResults[["gState"]] <- createJaspState(bundle, dependencies = deps)
    }
  }
  b <- jaspResults[["gState"]]$object
  g <- b$fit
  if (is.null(jaspResults[["weights"]])) {
    table <- .ratingScaleTable(gettext("Fixed criterion composite"), b$weights,
      c(criterion = gettext("Criterion"), weight = gettext("Score weight")), deps, 1)
    table$addFootnote(gettextf("Complete scoring occasions: %1$d. Omitted occasions with a missing score or model ID: %2$d. All fixed criteria are required. SEM is in the units of the weighted score.", b$used, b$omitted))
    if (is.character(g)) table$addFootnote(gettextf("G- and D-study unavailable: %s", gettext(g)))
    jaspResults[["weights"]] <- table
  }
  if (is.character(g)) return()
  if (is.null(jaspResults[["components"]])) {
    table <- .ratingScaleTable(gettext("G-study variance components"), g$variance_components,
      c(Component = gettext("Component"), RawEstimate = gettext("Raw variance"), Estimate = gettext("Variance used"),
        PercentVariance = gettextf("Variance (%%)")), deps, 2)
    table$addFootnote(gettext("Henderson Method 1. Composite components include cross-criterion covariance; negative variance estimates are set to zero for projection."))
    jaspResults[["components"]] <- table
    jaspResults[["observed"]] <- .ratingScaleTable(gettext("Observed assignment"), g$g_study_summary,
      c(G = gettext("G (relative)"), Phi = gettext("Phi (absolute)"), RelSEM = gettext("Relative SEM"),
        AbsSEM = gettext("Absolute SEM"), GStatus = gettext("G status"), PhiStatus = gettext("Phi status")), deps, 3)
  }
  if (is.null(jaspResults[["plans"]]) || (isTRUE(options$planPlot) && is.null(jaspResults[["planFigure"]]))) {
    grid <- data.frame(Rater = c(options$ratersA, options$ratersB), Task = c(options$tasksA, options$tasksB))
    d <- mfrmr::mfrm_d_study(g, design_grid = grid)
    d$Plan <- c("A", "B")
    d$Ratings <- d$TotalRatingsPerPerson * nrow(b$weights)
    if (is.null(jaspResults[["plans"]])) {
      table <- .ratingScaleTable(gettext("D-study scoring plans"), d, c(Plan = gettext("Plan"),
        Rater = if (nested) gettext("Raters per task") else gettext("Total raters"), Task = gettext("Tasks"), TotalRatingsPerPerson = gettext("Readings/person"),
        Ratings = gettext("Criterion ratings/person"), G = gettext("G (relative)"), Phi = gettext("Phi (absolute)"),
        RelSEM = gettext("Relative SEM"), AbsSEM = gettext("Absolute SEM"),
        GStatus = gettext("G status"), PhiStatus = gettext("Phi status")), plans, 4)
      table$addFootnote(if (nested) gettext("Each task has its own rater pool. Rater counts are per task.")
                        else gettext("The same rater pool is crossed with tasks."))
      table$addFootnote(gettext("One reading rates all fixed criteria. G concerns relative standing and Phi concerns absolute scores. Changing the number of tasks changes the amount of task sampling."))
      jaspResults[["plans"]] <- table
    }
    if (isTRUE(options$planPlot) && is.null(jaspResults[["planFigure"]]) && any(is.finite(c(d$G, d$Phi)))) {
      fig <- createJaspPlot(title = gettext("Projected coefficients by scoring plan"), width = 610, height = 420,
                            dependencies = c(plans, "planPlot"), position = 6)
      jaspResults[["planFigure"]] <- fig
      labels <- if (nested) gettextf("Plan %1$s\nRaters/task: %2$d, tasks: %3$d", d$Plan, d$Rater, d$Task)
                else gettextf("Plan %1$s\nTotal raters: %2$d, tasks: %3$d", d$Plan, d$Rater, d$Task)
      points <- data.frame(Plan = rep(labels, 2L), Metric = rep(c(gettext("G (relative)"), gettext("Phi (absolute)")), each = nrow(d)),
                           Coefficient = c(d$G, d$Phi))
      fig$plotObject <- ggplot2::ggplot(points, ggplot2::aes(x = .data$Plan, y = .data$Coefficient)) +
        ggplot2::geom_point(size = 3, na.rm = TRUE) + ggplot2::facet_wrap(~ Metric) +
        ggplot2::scale_y_continuous(limits = c(0, 1)) +
        ggplot2::labs(x = NULL, y = gettext("Projected coefficient")) + ggplot2::theme_bw()
    }
  }
  if (isTRUE(options$variancePlot) && is.null(jaspResults[["varianceFigure"]]) &&
      any(is.finite(g$variance_components$PercentVariance))) {
    fig <- createJaspPlot(title = gettext("Composite variance components"), width = 610, height = 420,
                          dependencies = c(deps, "variancePlot"), position = 5)
    jaspResults[["varianceFigure"]] <- fig
    fig$plotObject <- plot(g, type = "variance")
  }
}
