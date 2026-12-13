mapExample <- function(method = "JML", wide = TRUE) {
  opts <- list(person = "Person", rater = "Rater", responseId = "EssayID",
    facets = "Task", estimationMethod = method, specifyRange = TRUE, ratingMin = 0L, ratingMax = 3L)
  if (wide) {
    opts$layout <- "wide"
    opts$criteria <- c("Content", "Organization", "Language")
  } else {
    opts$facets <- c("Task", "Criterion")
    opts$score <- "Score"
  }
  .ratingScaleFit(read.csv(rubricExample(if (wide) "rubric-wide.csv" else "rubric-long.csv")), opts)
}

test_that("pathway coordinates follow the requested facet, statistic and method", {
  for (method in c("JML", "MML")) {
    fit <- mapExample(method)$fit
    tab <- as.data.frame(fit, component = "facets")
    for (facet in c("Rater", "Criterion")) {
      for (stat in c("infit", "outfit")) {
        cols <- .ratingFitColumns(method == "JML", "posterior")
        p <- .ratingPathwayPlot(fit, facet, stat, cols, facet == "Rater")
        ref <- tab[tab$Facet == facet, ]
        ref <- ref[match(p$data$Level, ref$Level), ]
        key <- names(cols)[if (stat == "outfit") 2L else 1L]
        expect_equal(p$data$Estimate, ref$Estimate)
        expect_equal(p$data$FitMnSq, ref[[key]])
        expect_equal(p$data$Ratings, ref$ObsCount)
        expect_equal(p$data$High, ref$Estimate + 1.96 * ref$RealSE)
      }
    }
    plugin <- .ratingPathwayPlot(fit, "Rater", "outfit", .ratingFitColumns(FALSE, "plugin"), TRUE)
    expect_equal(plugin$data$FitMnSq, tab$OutfitMnSq[tab$Facet == "Rater"])
    expect_match(jaspGraphs::convertGgplotToPlotly(plugin), "R01")
  }
})

test_that("FACETS 4.5.4 printed mean squares are the pathway horizontal coordinates", {
  refs <- read.csv(test_path("fixtures", "facets-454-rater-fit.csv"))
  for (end in c(0, 3)) {
    ratings <- read.csv(test_path("fixtures", paste0("facets-454-", end, ".csv")))
    f <- mfrmr::fit_mfrm(ratings, "Person", c("Rater", "Criterion"), "Score",
      model = "PCM", step_facet = "Criterion", method = "JML")
    ref <- refs[refs$case == paste0(end, "_1_0.3"), ]
    for (stat in c("infit", "outfit")) {
      plot <- .ratingPathwayPlot(f, "Rater", stat, .ratingFitColumns(TRUE, NULL), TRUE)
      expected <- if (stat == "infit") ref$InfitMS else ref$OutfitMS
      expect_equal(round(plot$data$FitMnSq[match(ref$Level, plot$data$Level)], 2), expected)
    }
  }
})

test_that("cell values preserve input row, sign, missing assignments and all usable counts", {
  cal <- mapExample()
  cells <- .ratingResidualCells(cal$fit, "Rater")
  grid <- cells$grid
  expect_equal(nrow(grid), 18)
  expect_equal(sum(grid$Total), 44)
  expect_equal(sum(grid$Used), 44)
  expect_equal(sum(grid$Total == 0), 3)
  expect_true(all(is.na(grid$Pearson[grid$Total == 0])))
  rows <- .ratingResidualDetails(cal$fit, cells, cal$sourceRows, "EssayID", NULL)$data
  expect_equal(nrow(rows), 15)
  expect_equal(rows$source[1:3], c(8, 3, 9))
  expect_equal(rows$field5[1:3], c("Content", "Organization", "Language"))
  expect_equal(rows$field2[c(1, 3)], c("E07", "E07"))
  expect_equal(round(rows$residual[1:3], 2), c(2.20, 2.16, -2.15))
  expect_equal(round(rows$expected[1:3], 2), c(2.10, 1.11, 1.89))
  flagged <- .ratingResidualCells(cal$fit, "Rater", TRUE)$grid
  expect_setequal(unique(flagged$Person), c("P02", "P04"))
  expect_equal(nrow(flagged), 6L)
  byCriterion <- .ratingResidualCells(cal$fit, "Criterion")$grid
  expect_equal(sum(byCriterion$Total), 44)
  expect_equal(round(byCriterion$Pearson[byCriterion$Person == "P04" & byCriterion$Level == "Content"], 2), 2.20)
  long <- mapExample(wide = FALSE)
  other <- .ratingResidualCells(long$fit, "Rater")
  expect_equal(other$grid$Pearson, grid$Pearson, tolerance = 1e-6)
  expect_equal(other$grid$Total, grid$Total)
  expect_match(.ratingResidualCells(cal$fit, "Rater", page = 2), "page")
  expect_match(.ratingResidualCells(mapExample("MML")$fit, "Rater", TRUE), "No person")
  p <- .ratingResidualPlot(cells, TRUE)
  expect_equal(sum(grepl("[*]", p$data$label)), 3L)
  expect_match(jaspGraphs::convertGgplotToPlotly(p), "P04")
})

test_that("residual pages partition retained ratings without changing the colour scale", {
  d <- mfrmr::load_mfrmr_data("example_core")
  f <- mfrmr::fit_mfrm(d, "Person", c("Rater", "Criterion"), "Score")
  pages <- lapply(1:3, function(k) .ratingResidualCells(f, "Rater", page = k))
  expect_equal(vapply(pages, function(p) nrow(p$grid), integer(1)), c(80L, 80L, 32L))
  expect_equal(sum(vapply(pages, function(p) sum(p$grid$Total), numeric(1))), 768)
  expect_equal(length(unique(vapply(pages, "[[", numeric(1), "limit"))), 1)
})

test_that("the JASP form restores both maps and identifies the same rows as Unexpected ratings", {
  d <- read.csv(rubricExample("rubric-wide.csv"))
  x <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = d, layout = "wide",
    person = ~Person, rater = ~Rater, responseId = ~EssayID, facets = ~Task,
    criteria = ~Content + Organization + Language, estimationMethod = "JML",
    pathwayMap = TRUE, pathwayStatistic = "outfit", residualMap = TRUE, residualDetails = TRUE,
    unexpectedRatings = TRUE, raterForest = FALSE), quiet = TRUE, view = FALSE)$results
  expect_null(x$error)
  expect_identical(x$pathway$collection$pathway_plot$status, "complete")
  expect_identical(x$residualMap$collection$residualMap_plot$status, "complete")
  top <- x$residualMap$collection$residualMap_ratings$data[1:3]
  for (key in c("source", "residual", "expected"))
    expect_equal(vapply(top, "[[", numeric(1), key), vapply(x$unexpected$data, "[[", numeric(1), key))
})
