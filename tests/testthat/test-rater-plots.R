test_that("JML scatter coordinates match FACETS 4.5.4 for both endpoint cases", {
  # Printed Table 7 mean squares have two decimals. Match rater ID, not row order.
  refs <- read.csv(test_path("fixtures", "facets-454-rater-fit.csv"))
  for (endpoint in c(0, 3)) {
    d <- read.csv(test_path("fixtures", paste0("facets-454-", endpoint, ".csv")))
    fit <- mfrmr::fit_mfrm(d, "Person", c("Rater", "Criterion"), "Score",
      model = "PCM", method = "JML", step_facet = "Criterion")
    cols <- .ratingFitColumns(TRUE, "posterior")
    rows <- .ratingRaterFitData(fit, "Rater", cols)
    expected <- refs[refs$case == paste0(endpoint, "_1_0.3"), ]
    at <- match(expected$Level, rows$Rater)
    expect_equal(rows$Ratings[at], expected$Count)
    p <- .ratingRaterFitPlot(rows, cols, TRUE)
    layers <- ggplot2::ggplot_build(p)$data
    expect_equal(layers[[1L]]$xintercept, 1)
    expect_equal(layers[[2L]]$yintercept, 1)
    expect_equal(round(layers[[3L]]$x[at], 2), expected$InfitMS)
    expect_equal(round(layers[[3L]]$y[at], 2), expected$OutfitMS)
  }
})

test_that("MML scatter uses the columns selected for the measure tables", {
  d <- read.csv(rubricExample("rubric-wide.csv"))
  o <- list(layout = "wide", person = "Person", rater = "Rater", facets = "Task",
    criteria = c("Content", "Organization", "Language"))
  fit <- .ratingScaleFit(d, o)$fit
  expected <- as.data.frame(fit, component = "facets")
  ref <- expected[expected$Facet == "Rater", ]
  post <- .ratingRaterFitData(fit, "Rater", .ratingFitColumns(FALSE, "posterior"))
  plug <- .ratingRaterFitData(fit, "Rater", .ratingFitColumns(FALSE, "plugin"))
  expect_equal(post$Infit, ref$PostInfitMnSq)
  expect_equal(post$Outfit, ref$PostOutfitMnSq)
  expect_equal(plug$Infit, ref$InfitMnSq)
  expect_equal(plug$Outfit, ref$OutfitMnSq)
  expect_equal(post$Ratings, c(15, 15, 14))
  expect_false(isTRUE(all.equal(post$Infit, plug$Infit)))
  json <- jaspGraphs::convertGgplotToPlotly(.ratingRaterFitPlot(post, .ratingFitColumns(FALSE, "posterior"), FALSE))
  expect_match(json, "R01")
})

test_that("the category legend displays a single percent sign in both languages", {
  rows <- data.frame(Rater = "R01", Score = 1L, Count = 1L, Total = 1L, Percent = 100)
  legend <- function(language) {
    localMessageLanguage(language)
    .ratingRaterCategoryPlot(rows, TRUE, 100)$scales$get_scales("fill")$name
  }
  expect_identical(legend("en"), "Within rater (%)")
  expect_identical(legend("ja"), "評価者ごとの割合（%）")
})

test_that("category use counts complete ratings, including zeros and unused endpoints", {
  wide <- list(layout = "wide", person = "Person", rater = "Rater", facets = "Task",
    criteria = c("Content", "Organization", "Language"))
  long <- list(person = "Person", rater = "Rater", facets = c("Task", "Criterion"), score = "Score")
  inspect <- function(d, o, max = 4L) {
    input <- .ratingScaleInput(d, o)
    observed <- .ratingObservedRatings(input, list(specifyRange = TRUE, ratingMin = 0L, ratingMax = max))
    .ratingRaterCategoryData(input, observed)
  }
  a <- inspect(read.csv(rubricExample("rubric-wide.csv")), wide)
  b <- inspect(read.csv(rubricExample("rubric-long.csv")), long)
  expect_equal(a, b)
  expect_equal(sum(a$Count), 44L)
  expect_equal(a$Count[a$Score == 0], c(1L, 0L, 0L))
  expect_equal(a$Count[a$Score == 4], rep(0L, 3))
  expect_equal(as.numeric(tapply(a$Percent, a$Rater, sum)), rep(100, 3))
  expect_equal(a$Percent[a$Rater == "R03" & a$Score == 2], 100 * 8 / 14)
  for (pct in c(TRUE, FALSE)) {
    p <- .ratingRaterCategoryPlot(a, pct, if (pct) 100 else max(a$Count))
    expect_equal(p$data$value, if (pct) a$Percent else a$Count)
    expect_equal(nrow(ggplot2::ggplot_build(p)$data[[1L]]), 15)
    expect_match(jaspGraphs::convertGgplotToPlotly(p), "R03")
  }
  d <- data.frame(Person = c(1, 2, 3), Rater = c(" X ", "X", " "), Task = "T", Criterion = "C", Score = c(0, 3, 2))
  sparse <- inspect(d, long, 1000000L)
  expect_equal(sparse$Score, c(0, 3))
  expect_equal(sparse$Total, c(2L, 2L))
  d <- data.frame(Person = 1:21, Rater = "X", Task = "T", Criterion = "C", Score = 0:20)
  expect_null(inspect(d, long, 20L))
})

test_that("the form separates descriptive counts from model-based fit", {
  d <- read.csv(rubricExample("rubric-long.csv"))
  run <- function(inspect, max, unit = "percent")
    jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = d, person = ~Person, rater = ~Rater,
      facets = ~Task + Criterion, score = ~Score, specifyRange = TRUE, ratingMin = 0L, ratingMax = max,
      inspectOnly = inspect, ratingCounts = TRUE, raterFitPlot = TRUE, raterForest = FALSE,
      raterCategoryPlot = TRUE, raterCategoryUnit = unit), quiet = TRUE, view = FALSE)$results
  before <- run(TRUE, 3L, "count")
  expect_null(before$error)
  expect_null(before$raterFit)
  expect_equal(before$raterCategories$collection$raterCategories_plot1$status, "complete")
  expect_equal(before$ratingCounts$collection$ratingCounts_rater$data[[1L]]$total, 15)
  ready <- run(FALSE, 3L)
  expect_null(ready$error)
  expect_equal(ready$raterFit$collection$raterFit_scatter$status, "complete")
  expect_match(ready$raterCategories$collection$raterCategories_guide$text, "Percentages")
  missing <- run(FALSE, 4L)
  expect_match(missing$raterFit$text, "unavailable")
  expect_equal(missing$raterCategories$collection$raterCategories_plot1$status, "complete")
})

test_that("severity labels distinguish fixed, missing and estimated locations", {
  d <- data.frame(Level = c("R01", "R03", "R02"), ObsCount = c(15, 14, 1),
    Estimate = c(.83, -.002, NA), Lower = c(-.10, NA, NA), Upper = c(1.76, NA, NA),
    Fixed = c(FALSE, TRUE, FALSE))
  panel <- ggplot2::ggplot_build(.ratingForestPlot(d, c(-1, 2)))$layout$panel_params[[1L]]
  expect_identical(panel$y$get_labels(), rev(d$Level))
  # ggplot2 rounds secondary break positions to the nearest 0.001.
  expect_lt(max(abs(panel$y.sec$break_positions() - panel$y$break_positions())), .00051)
  expect_identical(panel$y.sec$get_labels(),
    c("n = 1    \u2014", "n = 14    0.00 (fixed)", "n = 15    +0.83  [-0.10, 1.76]"))
})
