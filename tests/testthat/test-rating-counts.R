test_that("counts preserve interior gaps and extremes even if model inference is withheld", {
  ratings <- read.csv(test_path("fixtures", "facets-jml-ratings.csv"))
  ratings$Score[ratings$Person == 1] <- rep_len(c(1L, 3L, 5L), 16L)
  ratings$Score[ratings$Person == 2] <- 4L
  ratings$Score[ratings$Person == 3] <- 5L
  run <- function(x, model) jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = x,
    person = ~Person, rater = ~Rater, facets = ~Criterion, score = ~Score,
    measurementModel = model, modelCriterion = "Criterion", estimationMethod = "JML",
    ratingCounts = TRUE, specifyRange = TRUE, ratingMin = 1, ratingMax = 5),
    quiet = TRUE, view = FALSE)$results
  fit <- run(ratings, "RSM")
  expect_null(fit$error)
  counts <- fit$ratingCounts$collection
  row <- function(id) Filter(function(r) r$id == id, counts$ratingCounts_person$data)[[1L]]
  keys <- paste0("category", 1:5)
  expect_equal(unname(unlist(row("1")[keys])), c(6, 0, 5, 0, 5))
  expect_equal(unname(unlist(row("2")[keys])), c(0, 0, 0, 16, 0))
  expect_equal(unname(unlist(row("3")[keys])), c(0, 0, 0, 0, 16))
  expect_equal(sum(vapply(counts$ratingCounts_rater$data, "[[", numeric(1), "total")), 768)
  ratings$Score[ratings$Criterion == 1] <- 4L
  held <- run(ratings, "PCM")
  expect_null(held$error)
  expect_equal(held$overview$data[[1]]$readiness, "Review required")
  expect_false(held$modelDetails$initCollapsed)
  expect_null(held$modelDetails$collection$modelDetails_facetMeasures)
  expect_equal(sum(vapply(held$ratingCounts$collection$ratingCounts_person$data, "[[", numeric(1), "total")), 768)
})

test_that("JML distinguishes calibration and fit counts for a ceiling criterion", {
  d <- read.csv(test_path("fixtures", "facets-jml-ratings.csv"))
  d$Score[d$Criterion == 4L] <- 5L
  run <- function() {
    gui <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = d, person = ~Person,
      rater = ~Rater, facets = ~Criterion, score = ~Score, measurementModel = "PCM",
      modelCriterion = "Criterion", estimationMethod = "JML", specifyRange = TRUE,
      ratingMin = 1L, ratingMax = 5L), quiet = TRUE, view = FALSE)$results
    expect_null(gui$error)
    expect_equal(gui$overview$data[[1L]]$ratings, 768)
    expect_null(gui$modelDetails$collection$modelDetails_facetMeasures)
    vapply(gui$overview$footnotes, "[[", "", "text")
  }
  en <- run()
  expect_true(any(startsWith(en, "Ordinary JML used 768 of 768 ratings for calibration.")))
  expect_true(any(startsWith(en, "Infit and outfit used 640 ratings.")))
  localAnalysisLanguage("ja")
  ja <- run()
  expect_true(any(grepl("全 768 評定のうち 768 評定を較正", ja, fixed = TRUE)))
  expect_true(any(grepl("Infit・Outfit の計算には 640 件", ja, fixed = TRUE)))
})

test_that("assignment inspection uses the same complete rows in either layout", {
  wide <- data.frame(p = c(" A ", "A", "B", "C"), r = c("X", "Y", "Y", NA),
                     c1 = c(-1, 1, 0, 0), c2 = c(NA, 1, 0, 1))
  fit <- function(x, wideFormat) {
    if (wideFormat)
      jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = x, layout = "wide", person = ~p,
        rater = ~r, criteria = ~c1 + c2, inspectOnly = TRUE, ratingCounts = TRUE,
        specifyRange = TRUE, ratingMin = -2, ratingMax = 1), quiet = TRUE, view = FALSE)$results
    else
      jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = x, person = ~p,
        rater = ~r, facets = ~criterion, score = ~score, inspectOnly = TRUE, ratingCounts = TRUE,
        specifyRange = TRUE, ratingMin = -2, ratingMax = 1), quiet = TRUE, view = FALSE)$results
  }
  a <- fit(wide, TRUE)
  long <- data.frame(p = wide$p, r = wide$r, utils::stack(wide[c("c1", "c2")]))
  names(long)[3:4] <- c("score", "criterion")
  b <- fit(long, FALSE)
  expect_null(a$error)
  expect_null(b$error)
  expect_null(a$overview)
  expect_equal(a$scoringSheet$data[[1]]$used, 5)
  for (key in c("ratingCounts_person", "ratingCounts_rater"))
    expect_equal(a$ratingCounts$collection[[key]]$data, b$ratingCounts$collection[[key]]$data)
  rows <- a$ratingCounts$collection$ratingCounts_person$data
  expect_equal(vapply(rows, "[[", "", "id"), c("A", "B"))
  expect_equal(vapply(rows, "[[", numeric(1), "category1"), c(0, 0))
  expect_equal(vapply(rows, "[[", numeric(1), "category3"), c(0, 2))
  expect_equal(vapply(rows, "[[", numeric(1), "total"), c(3, 2))
})

test_that("wide rubrics show observed pairs and an unassigned rater adds no table", {
  x <- data.frame(p = c("A", "A", "B"), task = c("I", "II", "I"), score = c(0, 0, 100))
  r <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = x, person = ~p, facets = ~task,
    score = ~score, ratingCounts = TRUE, inspectOnly = TRUE), quiet = TRUE, view = FALSE)$results
  expect_null(r$error)
  tabs <- r$ratingCounts$collection
  expect_null(tabs$ratingCounts_rater)
  expect_equal(vapply(tabs$ratingCounts_person$data, "[[", numeric(1), "count"), c(2, 1))
})

test_that("the same ratings use mfrmr's inferred or declared bounds and JML inference", {
  d <- read.csv(test_path("fixtures", "facets-jml-ratings.csv"))
  d$Score <- pmin(d$Score, 4L)
  d$Score[d$Person == 2L] <- 4L
  # An excluded record must not supply the missing top category.
  d <- rbind(d, data.frame(Person = NA_integer_, Rater = 1L, Criterion = 1L, Score = 5L))
  notes <- function(table) vapply(table$footnotes, "[[", "", "text")
  for (specified in c(FALSE, TRUE)) {
    gui <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = d, person = ~Person, rater = ~Rater,
      facets = ~Criterion, score = ~Score, estimationMethod = "JML", specifyRange = specified,
      ratingMin = 1L, ratingMax = 5L, ratingCounts = TRUE), quiet = TRUE, view = FALSE)$results
    fit <- suppressWarnings(mfrmr::fit_mfrm(d, "Person", c("Rater", "Criterion"), "Score",
      method = "JML", rating_min = if (specified) 1L, rating_max = if (specified) 5L))
    expect_null(gui$error)
    summary <- gui$overview$data[[1L]]
    expect_equal(summary$ratings, fit$n_obs)
    expect_equal(summary$maximum, fit$rating_max)
    expect_equal(summary$perfect, sum(fit$person$ExtremeFlag == 1L))
    expect_equal(summary$readiness == "Ready", fit$readiness$ready)
    thresholds <- gui$modelDetails$collection$modelDetails_thresholds$data
    expect_equal(vapply(thresholds, "[[", numeric(1), "ToCategory"), fit$steps$ToCategory)
    rangeNote <- if (specified) "Specified rubric range: 1 to 5. Observed minimum: 1. Observed maximum: 4."
                 else "Range inferred from retained ratings: 1 to 4."
    for (table in c(list(gui$overview), gui$ratingCounts$collection))
      expect_true(any(startsWith(notes(table), rangeNote)))
    if (specified) {
      expect_false(fit$readiness$ready)
      expect_false(gui$modelDetails$initCollapsed)
      expect_true(all(vapply(thresholds, function(row) identical(row$Estimate, "") &&
                             identical(row$ModelSE, ""), logical(1L))))
      expect_true(any(grepl("No retained ratings in categories 5.", notes(gui$modelDetails$collection$modelDetails_thresholds), fixed = TRUE)))
      expect_null(gui$personDetails)
    } else {
      expect_true(fit$readiness$ready)
      expect_equal(vapply(thresholds, "[[", numeric(1), "Estimate"), fit$steps$Estimate, tolerance = 1e-7)
      row <- Filter(function(r) r$Person == "2", gui$personDetails$collection$personDetails_personMeasures$data)[[1L]]
      expect_equal(row$ExtremeScore, "All ratings at maximum")
      expect_equal(row$Estimate, "")
    }
  }
})
