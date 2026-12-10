# The pinned engine returns formatted English text. Capture its values verbatim so
# column names, participant IDs and formatted numbers never become translation keys.
.ratingFormatMessage <- function(text, formats) {
  for (format in formats) {
    pattern <- paste0("^\\Q", gsub("%s", "\\E(.+?)\\Q", format, fixed = TRUE), "\\E$")
    fields <- regmatches(text, regexec(pattern, text, perl = TRUE))[[1L]]
    if (length(fields))
      return(do.call(sprintf, c(gettext(format), as.list(fields[-1L]))))
  }
  text
}

.ratingEngineWarning <- function(note) {
  gap <- "Missing intermediate score categories. Preserved rubric codes. Observed score (count): %s."
  if (startsWith(note, "Missing intermediate score categories.")) {
    parts <- strsplit(note, " Single ratings next to a gap: ", fixed = TRUE)[[1L]]
    summary <- .ratingFormatMessage(parts[1L], gap)
    if (length(parts) == 1L) return(summary)
    singles <- strsplit(sub("\\.$", "", parts[2L]), ", ", fixed = TRUE)[[1L]]
    singles <- vapply(singles, .ratingFormatMessage, character(1), formats = "%s at input row %s")
    return(paste(summary, gettextf("Single ratings next to a gap: %s.", paste(singles, collapse = ", "))))
  }
  .ratingFormatMessage(gettext(note), c(
    "Omitted %s rating row(s). First row: %s. Missing IDs: %s, missing scores: %s, missing weights: %s, zero weights: %s.",
    "Trimmed whitespace in rating IDs: %s.",
    "Repeated person-facet cells: %s additional rating row(s). Review repeat occasions before inference (or set `repeated_ratings = 'independent'` for independent repeat occasions).",
    "Repeated person-facet cells: %s additional rating row(s). Unused column(s) in `data` that distinguish these rows: %s. Did you omit a facet in `facets = c(...)`? Otherwise review repeat occasions before inference (or set `repeated_ratings = 'independent'`).",
    "Disconnected rating design detected (%s disjoint subsets across Person and active facets). Relative locations across subsets are not jointly identified without common links or anchors; inspect check_mfrm_connectivity().",
    "The Person-by-%s graph has %s components with no shared persons between them. Cross-component comparisons rely on calibration assumptions or anchors.",
    "The Person-by-%s graph loses connectivity if an individual linking person is removed: %s.",
    "Additive facet design matrix is rank-deficient across (%s): rank %s < %s free facet parameters (nullity = %s). Check for confounded facets (e.g., nested/panel-mode-cohort collinearity) or supply identifying anchors.",
    "No finite structural %s estimate: a likelihood-increasing boundary direction was detected. Inference requires review."
  ))
}

.ratingScalePlot <- function(fit, type, wide = FALSE) {
  p <- plot(fit, type = type)
  if (type == "category_curves") {
    for (key in c("colour", "linetype", "shape")) {
      scale <- p$scales$get_scales(key)
      scale$name <- gettext("Category")
    }
    return(p + ggplot2::labs(x = gettext("Latent Measure Relative to Element Location (Logits)"),
                             y = gettext("Category Response Probability")))
  }

  p$labels$x <- .ratingFormatMessage(p$labels$x, c("Person count (N = %s; bin width %s logits)", "Person ability (N = %s)"))
  p$labels$y <- gettext("Logits")
  axis <- p$scales$get_scales("x")
  facets <- unique(fit$facets$Facet[is.finite(fit$facets$Estimate)])
  stepColumn <- length(facets) + 2L
  # Histogram ticks and fitted facets precede the engine's step and fair-average columns.
  generated <- axis$breaks < 2 | axis$breaks >= stepColumn
  axis$labels[generated] <- gettext(axis$labels[generated])
  if (wide && gettext("Criterion") != "Criterion") {
    # Wide input adds one criterion facet after the user-assigned facets.
    criterion <- utils::tail(fit$encoding$base_facets, 1L)
    column <- match(criterion, facets)
    if (!is.na(column))
      axis$labels[axis$breaks == column + 1L] <- utils::tail(make.unique(c(as.character(facets[-column]), gettext("Criterion"))), 1L)
  }
  steps <- fit$steps
  for (layer in p$layers) {
    d <- layer$data
    if (!is.data.frame(d) || !all(c("XPos", "Label", "Element") %in% names(d))) next
    rows <- which(d$XPos == stepColumn)
    if (length(rows)) {
      i <- match(d$Element[rows], steps$Step)
      layer$data$Label[rows] <- gettextf("%1$s to %2$s", steps$FromCategory[i], steps$ToCategory[i])
    }
  }
  p
}

.ratingForest <- function(fit, rater, deps) {
  out <- createJaspContainer(title = gettext("Rater severity (forest plot)"), dependencies = deps, position = 5)
  data <- fit$facets[fit$facets$Facet == rater, c("Level", "Estimate", "ModelSE"), drop = FALSE]
  reason <- if (fit$connectivity$n_subsets > 1L)
    gettext("The rating design contains disconnected groups. A common severity plot is unavailable.")
  else if (nrow(data) < 2L)
    gettext("At least two rated rater levels are needed to compare severity.")
  else if (!any(is.finite(data$Estimate)))
    gettext("No finite rater severity estimates are available.")
  if (!is.null(reason)) {
    out[["status"]] <- createJaspHtml(text = reason)
    return(out)
  }

  data <- data[order(-data$Estimate, as.character(data$Level), na.last = TRUE), ]
  data$Level <- as.character(data$Level)
  margin <- stats::qnorm(.975) * data$ModelSE
  margin[!is.finite(margin) | margin <= 0] <- NA_real_
  data$Lower <- data$Estimate - margin
  data$Upper <- data$Estimate + margin
  limits <- range(c(0, data$Estimate, data$Lower, data$Upper), finite = TRUE)
  if (diff(limits) == 0) limits <- limits + c(-.5, .5)
  out[["guide"]] <- createJaspHtml(position = 1, text = gettextf("Higher logits indicate greater severity. The dashed line marks zero on the calibration scale. Each interval is an individual 95%% Wald interval using the model SE."))
  if (any(!is.finite(data$Estimate) | !is.finite(margin)))
    out[["missing"]] <- createJaspHtml(position = 2, text = gettext("A label without a point has no finite estimate. A point without a line has no positive finite model SE."))

  pageSize <- 25L
  for (first in seq.int(1L, nrow(data), by = pageSize)) {
    last <- min(first + pageSize - 1L, nrow(data))
    rows <- data[first:last, , drop = FALSE]
    rows$Level <- factor(rows$Level, levels = rev(rows$Level))
    title <- if (nrow(data) > pageSize) gettextf("Raters %1$d\u2013%2$d of %3$d", first, last, nrow(data))
             else gettext("Severity estimates")
    figure <- createJaspPlot(title = title, width = 610, height = max(200, 95 + 22 * nrow(rows)),
                             position = 3L + first)
    figure$plotObject <- ggplot2::ggplot(rows, ggplot2::aes(y = .data$Level)) +
      ggplot2::geom_vline(xintercept = 0, linetype = "dashed", colour = "grey55") +
      ggplot2::geom_segment(ggplot2::aes(x = .data$Lower, xend = .data$Upper, yend = .data$Level), na.rm = TRUE) +
      ggplot2::geom_point(ggplot2::aes(x = .data$Estimate), size = 2, na.rm = TRUE) +
      ggplot2::scale_x_continuous(limits = limits) +
      ggplot2::scale_y_discrete(drop = FALSE) +
      ggplot2::labs(x = gettext("Rater severity (logits)"), y = NULL) +
      ggplot2::theme_bw() +
      ggplot2::theme(panel.grid.major.y = ggplot2::element_blank(),
                     panel.grid.minor = ggplot2::element_blank())
    out[[paste0("plot", first)]] <- figure
  }
  out
}

.ratingPerformanceCount <- function(counts, response) {
  missing <- is.na(counts)
  if (!any(missing)) return(counts)
  label <- if (length(response)) gettext("Unknown (missing performance ID)") else
    gettext("Unknown (no performance ID assigned)")
  if (all(missing)) return(rep(label, length(counts)))
  values <- as.list(counts)
  values[missing] <- label
  createMixedColumn(values, ifelse(missing, "string", "integer"))
}

.ratingCitations <- function(jaspResults) {
  jaspResults$addCitation(c(
    sprintf("Komuro, R. MFRM & G-theory. JASP module version %s. https://github.com/Ryuya-dot-com/jaspMfrmr",
            as.character(utils::packageVersion("jaspMfrmr"))),
    sprintf("Komuro, R. mfrmr: Fast Estimation, Diagnostics, and Generalizability for Many-Facet Models. R package version %s. https://doi.org/10.32614/CRAN.package.mfrmr",
            as.character(utils::packageVersion("mfrmr")))
  ))
}
