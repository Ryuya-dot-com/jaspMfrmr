.ratingResidualPca <- function(jaspResults, fit, grouping, deps) {
  diag <- tryCatch(mfrmr::diagnose_mfrm(fit, residual_pca = grouping, pca_max_factors = 1L), error = identity)
  title <- gettext("Residual PCA: first contrast")
  if (inherits(diag, "error")) {
    jaspResults[["pcaSummary"]] <- .ratingScaleTable(title, data.frame(reason = conditionMessage(diag)),
      c(reason = gettext("Unavailable")), deps, 15)
    return()
  }
  results <- diag$residual_pca_by_facet
  facets <- as.list(names(results))
  labels <- names(results)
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
      status = if (is.null(x$error)) gettext("Available") else gettext(x$error))
    if (is.null(x$error)) {
      fig <- createJaspPlot(title = gettextf("Residual loadings: %s", labels[i]),
                            width = 610, height = 420, dependencies = deps, position = 15 + i)
      jaspResults[[paste0("pcaPlot", i)]] <- fig
      fig$plotObject <- plot(diag, type = "residual_pca", facet = facets[[i]])
    }
  }
  tab <- .ratingScaleTable(title, do.call(rbind, rows), c(group = gettext("Columns"),
    eigenvalue = gettext("First eigenvalue"), minPersons = gettext("Min. shared persons"),
    maxPersons = gettext("Max. shared persons"), status = gettext("Status")), deps, 15)
  tab$addFootnote(gettext("Rows are persons. Standardized residuals are averaged within each person and level or joint context. Correlations use pairwise shared persons. Loadings are exploratory and their signs can be reversed."))
  jaspResults[["pcaSummary"]] <- tab
}
