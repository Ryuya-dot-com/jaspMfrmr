.ratingResidualPca <- function(jaspResults, fit, grouping, deps, displayLabels = NULL) {
  diag <- tryCatch(mfrmr::diagnose_mfrm(fit, residual_pca = grouping, pca_max_factors = 1L), error = identity)
  title <- gettext("Residual PCA: first contrast")
  if (inherits(diag, "error")) {
    jaspResults[["pcaSummary"]] <- .ratingScaleTable(title, data.frame(reason = gettext(conditionMessage(diag))),
      c(reason = gettext("Unavailable")), deps, 15)
    return()
  }
  results <- diag$residual_pca_by_facet
  facets <- as.list(names(results))
  labels <- .ratingLabels(names(results), displayLabels)
  if (!is.null(diag$residual_pca_overall)) {
    results <- c(results, list(diag$residual_pca_overall))
    facets <- c(facets, list(NULL))
    labels <- c(labels, gettext("Joint rating contexts"))
  }
  rows <- vector("list", length(results))
  for (i in seq_along(results)) {
    x <- results[[i]]
    overlap <- if (!is.null(x$residual_matrix) && ncol(x$residual_matrix) > 1L) {
      counts <- crossprod(is.finite(as.matrix(x$residual_matrix)) * 1L)
      counts[upper.tri(counts)]
    }
    rows[[i]] <- data.frame(group = labels[i],
      eigenvalue = if (is.null(x$error)) x$pca$values[1L] else NA_real_,
      minPersons = if (length(overlap)) min(overlap) else NA_integer_,
      maxPersons = if (length(overlap)) max(overlap) else NA_integer_,
      status = if (is.null(x$error)) gettext("Available") else gettextf("Withheld (%d)", i))
    if (is.null(x$error)) {
      fig <- createJaspPlot(title = gettextf("Residual loadings: %s", labels[i]),
                            width = 610, height = 420, dependencies = deps, position = 15 + i)
      jaspResults[[paste0("pcaPlot", i)]] <- fig
      fig$plotObject <- plot(diag, type = "residual_pca", facet = facets[[i]], palette = "viridis") +
        ggplot2::labs(x = gettext("Loading on first residual contrast"),
                      y = if (length(facets[[i]])) labels[i])
    }
  }
  tab <- .ratingScaleTable(title, do.call(rbind, rows), c(group = gettext("Columns"),
    eigenvalue = gettext("First eigenvalue"), minPersons = gettext("Min. shared persons"),
    maxPersons = gettext("Max. shared persons"), status = gettext("Status")), deps, 15)
  for (i in seq_along(results)) {
    reason <- results[[i]]$error
    if (!is.null(reason)) tab$addFootnote(gettextf("Withheld (%1$d). %2$s", i, gettext(reason)))
  }
  tab$addFootnote(gettext("These patterns alone cannot establish a halo effect or differential facet functioning."))
  tab$addFootnote(gettext("Rows are persons. Standardized residuals are averaged within each person and level or joint context. Correlations use pairwise shared persons. Loadings are exploratory and their signs can be reversed."))
  jaspResults[["pcaSummary"]] <- tab
}
