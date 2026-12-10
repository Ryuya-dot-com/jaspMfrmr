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
  one <- Filter(function(row) row$LevelA == "2" && row$LevelB == "1", x$data)[[1L]]
  expect_equal(one$ObsCount, 1)
  expect_identical(one$pAdj, "")
  expect_match(one$note, "Extreme cell total adjusted")
  expect_match(one$note, "Cell test unavailable")
})
