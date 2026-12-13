personPlotScores <- function(file) {
  analysis <- savedRubricAnalysis(file)
  opts <- analysis$options
  opts$person <- "Person"
  opts$facets <- "Task"
  opts$rater <- "Rater"
  opts$responseId <- "EssayID"
  opts$criteria <- c("Content", "Organization", "Language")
  fit <- .ratingScaleFit(read.csv(rubricExample("rubric-wide.csv")), opts)$fit
  plan <- .ratingReferencePlan(fit, opts)
  ref <- mfrmr::fair_average_table(fit, facets = "Person", reference_plan = plan, fair_se = TRUE)
  scores <- as.data.frame(fit, component = "person")[c("Person", "ObsAvg", "FairM")]
  scores <- cbind(scores, ref$reference_scores[match(scores$Person, ref$reference_scores$Person),
    c("Estimate", "Lower", "Upper", "Uncertainty")])
  list(scores = scores, saved = analysis$results$fairScores$data)
}

test_that("person plot coordinates match the installed writing examples on the original scale", {
  for (file in c("rubric-comparisons.jasp", "rubric-jml.jasp")) {
    example <- personPlotScores(file)
    for (row in example$saved) {
      pts <- .ratingPersonPoints(example$scores, row$Person)
      expect_equal(pts$Rating, c(row$ObsAvg, row$FairM, row$Estimate), tolerance = 1e-6)
      expect_equal(pts$Lower, c(NA, NA, row$Lower), tolerance = 1e-6)
      expect_equal(pts$Upper, c(NA, NA, row$Upper), tolerance = 1e-6)
    }
    first <- .ratingPersonPoints(example$scores)
    expect_identical(unique(first$Person), "P01")
    p <- .ratingPersonPlot(first, 0, 3)
    expect_equal(p$layers[[1]]$data$Person, "P01")
    expect_equal(as.character(p$layers[[1]]$data$Kind), "plan")
    expect_match(jaspGraphs::convertGgplotToPlotly(p), "1.00")
    if (file == "rubric-comparisons.jasp") {
      expect_equal(p$data$Value, c("1.00", "1.11", "1.32"))
      expect_equal(round(c(first$Lower[3], first$Upper[3]), 2), c(.96, 1.70))
    }
  }
})

test_that("selecting a person preserves IDs and never invents an interval", {
  scores <- data.frame(Person = c("001", "01"), ObsAvg = c(1, 3), FairM = c(1.2, 2.7))
  points <- .ratingPersonPoints(scores, "01")
  expect_equal(points$Rating, c(3, 2.7))
  expect_equal(.ratingPersonPoints(scores, "001")$Rating, c(1, 1.2))
  expect_null(.ratingPersonPoints(scores, "1"))
  expect_null(.ratingPersonPoints(scores[0, ]))
  expect_equal(length(.ratingPersonPlot(points, 1, 4)$layers), 2L)
  scores$Estimate <- c(1.3, 2.8)
  scores$Lower <- c(1.1, 2.6)
  scores$Upper <- c(1.6, 3.1)
  for (status in c("fixed_by_design", "unavailable", "inference_not_ready")) {
    scores$Uncertainty <- status
    pt <- .ratingPersonPoints(scores)
    expect_equal(pt$Rating, c(1, 1.2, 1.3))
    expect_true(all(is.na(pt$Lower) & is.na(pt$Upper)))
    expect_equal(length(.ratingPersonPlot(pt, 1, 4)$layers), 2L)
  }
  scores$Uncertainty <- "conditional_normal_ability_interval"
  scores$Upper[1] <- NA_real_
  expect_true(all(is.na(.ratingPersonPoints(scores)$Lower)))
  scores$Estimate[1] <- NA_real_
  expect_equal(.ratingPersonPlot(.ratingPersonPoints(scores), 1, 4)$data$Value[3], "\u2014")
})

test_that("the JASP form adds the selected person's plot without changing the score table", {
  d <- read.csv(rubricExample("rubric-wide.csv"))
  x <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = d, layout = "wide",
    person = ~Person, rater = ~Rater, responseId = ~EssayID, facets = ~Task,
    criteria = ~Content + Organization + Language, fairAverage = TRUE, commonPlan = TRUE,
    planMode = "custom", planCells = "Rater\tTask\tCriterion\tWeight\nR01\tEssay A\tContent\t1\nR02\tEssay B\tLanguage\t3",
    scoreComparison = TRUE, scorePerson = "P04", raterForest = FALSE),
    quiet = TRUE, view = FALSE)$results
  expect_null(x$error)
  p <- x$scoreComparison$collection$scoreComparison_plot
  expect_identical(p$status, "complete")
  expect_match(p$title, "P04")
  expect_length(x$fairScores$data, 6L)
  expect_equal(round(x$fairScores$data[[1]]$Estimate, 2), 1.32)
  expect_equal(vapply(x$referencePlan$data, "[[", numeric(1), "plan4"), c(.25, .75))
})
