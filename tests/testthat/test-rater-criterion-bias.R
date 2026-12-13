biasResult <- function(data, ...) {
  jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = data, person = ~Person,
    score = ~Score, rater = ~Rater, facets = ~Criterion, raterCriterionBias = TRUE, ...),
    quiet = TRUE, view = FALSE)$results
}

test_that("the JML rater-by-criterion table reproduces FACETS 4.5.3 Table 13.1.1", {
  ratings <- read.csv(test_path("fixtures", "facets-jml-ratings.csv"))
  x <- biasResult(ratings, estimationMethod = "JML", biasCriterion = "Criterion")
  rows <- do.call(rbind, lapply(x$raterCriterionBias$data, as.data.frame))
  # Original printed FACETS cell tests, same 768 ratings, severity positive for lower scores.
  ref <- read.csv(test_path("fixtures", "facets-table13.csv"))
  ids <- paste(rows$LevelA, rows$LevelB)
  expected <- paste(ref$Rater, ref$Criterion)
  expect_setequal(ids, expected)
  rows <- rows[match(expected, ids), ]
  precision <- c(ObsCount = 0, ObsExpAvg = .0051, BiasSize = .00015, BiasSE = .00015,
                 t = .0051, df = 0, pValue = .00015)
  for (stat in names(precision))
    expect_lte(max(abs(rows[[stat]] - ref[[stat]])), precision[[stat]], label = stat)
  expect_equal(rows$pAdj, stats::p.adjust(rows$pValue, "holm"))
  expect_equal(rows$PersonCount, rows$ObsCount)
  notes <- vapply(x$raterCriterionBias$footnotes, "[[", "", "text")
  expect_true(any(grepl("16 tested combinations", notes)))
  expect_false(any(grepl("more than one rating", notes)))
  expect_lt(rows$pValue[1L], .05)
  expect_gt(rows$pAdj[1L], .7)
})

test_that("a local MML cell estimate uses the selected criterion in either layout", {
  long <- read.csv(rubricExample("rubric-long.csv"))
  names(long)[names(long) == "Criterion"] <- "採点観点"
  x <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = long, person = ~Person,
    rater = ~Rater, score = ~Score, facets = ~Task + 採点観点, raterCriterionBias = TRUE,
    biasCriterion = "採点観点"), quiet = TRUE, view = FALSE)$results
  wide <- read.csv(rubricExample("rubric-wide.csv"))
  y <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = wide, layout = "wide",
    person = ~Person, rater = ~Rater, facets = ~Task, criteria = ~Content + Organization + Language,
    raterCriterionBias = TRUE), quiet = TRUE, view = FALSE)$results
  expect_equal(length(x$raterCriterionBias$data), 9L)
  expect_equal(x$raterCriterionBias$data, y$raterCriterionBias$data, tolerance = 1e-6)
  target <- Filter(function(row) row$LevelA == "R01" && row$LevelB == "Language", y$raterCriterionBias$data)[[1L]]
  expect_gt(target$BiasSize, 1.4)
  expect_lt(target$ObsExpAvg, -.36)
  expect_equal(target$ObsCount, 5)

  x <- biasResult(mfrmr::load_mfrmr_data("example_bias"), biasCriterion = "Criterion")
  cells <- x$raterCriterionBias$data
  strongest <- cells[[which.max(vapply(cells, "[[", numeric(1), "BiasSize"))]]
  expect_identical(c(strongest$LevelA, strongest$LevelB), c("R04", "Accuracy"))
  expect_equal(strongest$pAdj, .1136402, tolerance = 1e-6)
})

test_that("unassigned roles, withheld calibration and sparse cells explain their limits", {
  d <- read.csv(test_path("fixtures", "facets-jml-ratings.csv"))
  missing <- biasResult(d)
  expect_match(missing$raterCriterionBias$data[[1L]]$reason, "select it")
  expect_equal(missing$overview$data[[1L]]$readiness, "Ready")
  bad <- biasResult(d, biasCriterion = "Criterion", specifyRange = TRUE, ratingMin = 1L, ratingMax = 6L)
  expect_match(bad$raterCriterionBias$data[[1L]]$reason, "Unobserved categories")
  expect_null(bad$raterCriterionBias$data[[1L]]$pAdj)
  for (facet in c("Rater", "Criterion")) {
    single <- biasResult(d[d[[facet]] == 1L, ], biasCriterion = "Criterion")
    expect_equal(single$overview$data[[1]]$readiness, "Ready")
    expect_match(single$raterCriterionBias$data[[1]]$reason, "at least two")
  }
  sparse <- d[!(d$Rater == 1 & d$Criterion == 1) & !(d$Rater == 2 & d$Criterion == 1 & d$Person != 1), ]
  sparse$Score[sparse$Rater == 2 & sparse$Criterion == 1] <- 1
  x <- biasResult(sparse, biasCriterion = "Criterion")$raterCriterionBias
  expect_length(x$data, 15)
  expect_true(any(grepl("14 tested combinations", vapply(x$footnotes, "[[", "", "text"))))
  one <- Filter(function(row) row$LevelA == "2" && row$LevelB == "1", x$data)[[1L]]
  expect_equal(one$ObsCount, 1)
  expect_identical(one$pAdj, "")
  expect_match(one$note, "Extreme cell total adjusted")
  expect_match(one$note, "Cell test unavailable")
})

test_that("both Table 14 directions match printed FACETS 4.5.4 PCM results at each endpoint", {
  # Same 268 unit-weight ratings per run, 0-3 scale, local extreme score adjustment 0.3.
  # Rater 4 on criterion 3 gave only minimum or only maximum ratings.
  # FACETS prints fewer decimals for larger values. Compare by IDs before rounding.
  ref <- read.csv(test_path("fixtures", "facets-table14.csv"))
  compare <- function(actual, expected, keys, estimate, se) {
    ids <- do.call(paste, actual[keys])
    targets <- do.call(paste, expected[c("target", "c1", "c2")[seq_along(keys)]])
    expect_length(ids, length(targets))
    expect_setequal(ids, targets)
    actual <- actual[match(targets, ids), ]
    expect_lte(max(abs(actual[[estimate]] - expected$F)), .0011)
    expect_lte(max(abs(actual[[se]] - expected$Fse)), .0011)
    expect_lte(max(abs(actual$t - expected$Ft)), .0051)
    expect_equal(actual$df, expected$Fdf)
    expect_lte(max(abs(actual$pValue - expected$Fp)), .00011)
    expect_equal(actual$pAdj, stats::p.adjust(actual$pValue, "holm"), tolerance = 1e-6)
    expect_equal(actual$pAdj < .05, stats::p.adjust(expected$Fp, "holm") < .05)
  }
  for (endpoint in c(0, 3)) {
    d <- read.csv(test_path("fixtures", paste0("facets-454-", endpoint, ".csv")))
    for (direction in c("raters", "criteria")) {
      x <- biasResult(d, estimationMethod = "JML", measurementModel = "PCM", modelCriterion = "Criterion",
        biasCriterion = "Criterion", biasContrasts = TRUE, biasDirection = direction,
        specifyRange = TRUE, ratingMin = 0L, ratingMax = 3L)
      if (direction == "raters") {
        cells <- do.call(rbind, lapply(x$raterCriterionBias$data, as.data.frame))
        compare(cells, ref[ref$end == endpoint & ref$family == "cell", ],
          c("LevelA", "LevelB"), "BiasSize", "BiasSE")
      }
      rows <- do.call(rbind, lapply(x$biasContrasts$data, as.data.frame))
      compare(rows, ref[ref$end == endpoint & ref$family == paste0("across_", direction), ],
        c("TargetLevel", "Context1", "Context2"), "Contrast", "ContrastSE")
    }
  }
})

test_that("the writing example links the same five Language ratings to both scoring layouts", {
  d <- read.csv(rubricExample("rubric-long.csv"))
  w <- read.csv(rubricExample("rubric-wide.csv"))
  long <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = d, person = ~Person, responseId = ~EssayID,
    score = ~Score, rater = ~Rater, facets = ~Task + Criterion, estimationMethod = "JML",
    raterCriterionBias = TRUE, biasCriterion = "Criterion", biasHeatmap = TRUE, biasContrasts = TRUE,
    biasRatings = TRUE, biasRaterLevel = "R01", biasCriterionLevel = "Language"), quiet = TRUE, view = FALSE)$results
  wide <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = w, layout = "wide", person = ~Person,
    responseId = ~EssayID, rater = ~Rater, facets = ~Task, criteria = ~Content + Organization + Language,
    estimationMethod = "JML", raterCriterionBias = TRUE, biasHeatmap = TRUE, biasContrasts = TRUE,
    biasRatings = TRUE, biasRaterLevel = "R01", biasWideLevel = "Language"), quiet = TRUE, view = FALSE)$results
  expect_length(long$biasContrasts$data, 9)
  expect_equal(long$biasContrasts$data, wide$biasContrasts$data, tolerance = 1e-6)
  pair <- Filter(function(z) z$TargetLevel == "Language" && z$Context1 == "R01" &&
    z$Context2 == "R02", long$biasContrasts$data)[[1L]]
  expect_equal(pair$Contrast, 4.098585, tolerance = 1e-6)
  expect_equal(pair$pValue, .03659123, tolerance = 1e-6)
  expect_equal(pair$pAdj, .3293211, tolerance = 1e-6)
  for (x in list(long, wide)) {
    expect_true("biasHeatmap_plot1" %in% names(x$biasHeatmap$collection))
    rows <- do.call(rbind, lapply(x$biasRatings$data, as.data.frame))
    expect_equal(nrow(rows), 5)
    expect_equal(rows$source, if (identical(x, long)) which(d$Rater == "R01" & d$Criterion == "Language") else
      which(w$Rater == "R01"))
    expect_equal(rows$field2, w$EssayID[w$Rater == "R01"])
    expect_equal(mean(rows$observed), 1.2)
    expect_equal(mean(rows$difference), -.3674593, tolerance = 1e-6)
    expect_equal(rows$observed - rows$expected, rows$difference, tolerance = 1e-6)
  }
})

test_that("sparse combinations remain missing and an untestable contrast stays untested", {
  d <- read.csv(test_path("fixtures", "facets-jml-ratings.csv"))
  sparse <- d[!(d$Rater == 1 & d$Criterion == 1) & !(d$Rater == 2 & d$Criterion == 1 & d$Person != 1), ]
  sparse$Score[sparse$Rater == 2 & sparse$Criterion == 1] <- 1
  x <- biasResult(sparse, biasCriterion = "Criterion", biasHeatmap = TRUE, biasContrasts = TRUE,
    biasRatings = TRUE, biasRaterLevel = "1", biasCriterionLevel = "1", estimationMethod = "JML")
  expect_match(x$biasRatings$data[[1]]$reason, "No usable")
  held <- Filter(function(z) z$TargetLevel == "1" && z$Context1 == "2", x$biasContrasts$data)
  expect_length(held, 2)
  expect_identical(held[[1]]$pAdj, "")
  expect_match(held[[1]]$note, "degrees of freedom")
  cells <- do.call(rbind, lapply(x$raterCriterionBias$data, as.data.frame))
  p <- .ratingBiasMapPlot(cells, as.character(1:4), as.character(1:4), max(abs(cells$BiasSize)))
  expect_equal(nrow(p$data), 16L)
  expect_equal(sum(is.na(p$data$BiasSize)), 1)
  expect_equal(p$data$label[is.na(p$data$BiasSize)], "\u2014")
  missing <- biasResult(d, biasCriterion = "Criterion", biasRatings = TRUE)
  expect_match(missing$biasRatings$data[[1]]$reason, "Select a rater")
  bad <- biasResult(d, biasCriterion = "Criterion", specifyRange = TRUE, ratingMin = 1L, ratingMax = 6L,
    biasContrasts = TRUE, biasHeatmap = TRUE, biasRatings = TRUE)
  expect_null(bad$biasHeatmap)
  expect_null(bad$biasContrasts)
  expect_null(bad$biasRatings)
})

test_that("Table 13 distinguishes people and ratings across tasks and excludes extreme JML persons", {
  d <- read.csv(test_path("fixtures", "facets-jml-ratings.csv"))
  d$Task <- ifelse(d$Person <= 24L, "First", "Second")
  d$Person <- (d$Person - 1L) %% 24L + 1L
  d$Score[d$Person == 1L] <- 5L
  # Unequal exposure for one cell. Some participants have only one usable rating there.
  d <- d[!(d$Rater == 1 & d$Criterion == 1 & d$Task == "Second" & d$Person <= 4), ]
  x <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = d, person = ~Person,
    rater = ~Rater, score = ~Score, facets = ~Task + Criterion, estimationMethod = "JML",
    raterCriterionBias = TRUE, biasCriterion = "Criterion"), quiet = TRUE, view = FALSE)$results
  expect_null(x$error)
  cells <- x$raterCriterionBias
  expect_length(cells$data, 16L)
  row <- Filter(function(z) z$LevelA == "1" && z$LevelB == "1", cells$data)[[1L]]
  expect_equal(row$ObsCount, 43)
  expect_equal(row$PersonCount, 23)
  expect_true(all(vapply(cells$data, function(z) z$PersonCount == 23, TRUE)))
  expect_true(any(grepl("more than one rating", vapply(cells$footnotes, "[[", "", "text"))))
})

test_that("heatmap symbols use unrounded cell tests and distinguish unavailable results", {
  cells <- data.frame(LevelA = "R1", LevelB = letters[1:4], BiasSize = c(1, -1, -.001, NA),
                      pAdj = c(.049999, .05, NA, NA))
  p <- .ratingBiasMapPlot(cells, "R1", letters[1:5], 1)
  expect_identical(p$data$label[match(letters[1:5], p$data$LevelB)],
                   c("+1.00*", "-1.00", "0.00\u2020", "\u2014", "\u2014"))
  expect_match(p$labels$caption, "Holm")
})
