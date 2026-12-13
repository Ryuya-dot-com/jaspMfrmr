test_that("overlap distinguishes shared persons, known zero, missing IDs and the diagonal", {
  base <- list(person = "Person", rater = "Rater", responseId = "EssayID")
  wide <- c(base, list(layout = "wide", facets = "Task", criteria = c("Content", "Organization", "Language")))
  long <- c(base, list(facets = c("Task", "Criterion"), score = "Score"))
  inspect <- function(d, o) .ratingScaleAudit(.ratingScaleInput(d, o))$overlap
  w <- read.csv(rubricExample("rubric-wide.csv"))
  x <- inspect(w, wide)
  expect_equal(x, inspect(read.csv(rubricExample("rubric-long.csv")), long))
  grid <- .ratingOverlapData(x)
  expect_equal(grid$count[grid$row == "R01" & grid$col == "R02"], 1)
  expect_equal(.ratingOverlapData(x, TRUE)$count[grid$row == "R02" & grid$col == "R01"], 4)
  expect_true(all(grid$label[as.character(grid$row) == as.character(grid$col)] == "\u2014"))
  w$EssayID <- seq_len(nrow(w))
  w$EssayID[1] <- NA
  sparse <- .ratingOverlapData(inspect(w, wide))
  expect_equal(sparse$label[sparse$row == "R02" & sparse$col == "R03"], "0")
  expect_equal(sparse$label[sparse$row == "R01" & sparse$col == "R02"], "?")
  wide$responseId <- NULL
  expect_true(all(is.na(.ratingOverlapData(inspect(w, wide))$count)))
  expect_null(inspect(w[w$Rater == "R01", ], wide))
  w$Person <- paste(w$Person, w$Rater)
  expect_true(all(inspect(w, wide)$persons == 0))
})

test_that("the assignment map is available before calibration", {
  data <- read.csv(rubricExample("rubric-long.csv"))
  x <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = data, person = ~Person,
    rater = ~Rater, facets = ~Task + Criterion, responseId = ~EssayID, score = ~Score,
    inspectOnly = TRUE, overlapMap = TRUE, overlapUnit = "persons"), quiet = TRUE, view = FALSE)$results
  expect_null(x$overview)
  expect_match(x$overlapMap$title, "Shared persons")
  expect_true("overlapMap_matrix" %in% names(x$overlapMap$collection))
})

test_that("specified exposures recover the reference conditional information and SE", {
  d <- mfrmr::load_mfrmr_data("example_core")
  fit <- mfrmr::fit_mfrm(d, "Person", c("Rater", "Criterion"), "Score")
  plan <- unique(d[c("Rater", "Criterion")])
  plan$Count <- 1L
  pastePlan <- function(x) paste(utils::capture.output(utils::write.table(x, sep = "\t", row.names = FALSE,
    quote = FALSE)), collapse = "\n")
  opts <- list(precisionCustom = TRUE, precisionPlanA = pastePlan(plan[plan$Rater %in% c("R01", "R02"), ]),
    precisionPlanB = pastePlan(plan), precisionTheta = 0)
  data <- .ratingPrecisionData(fit, opts)
  tab <- data[data$reference, ]
  expect_equal(tab$count, c(8, 16))
  expect_equal(round(tab$SE, 3), c(.429, .303))
  expect_equal(round(tab$Information, 3), c(5.427, 10.920))
  expect_equal(data$SE, 1 / sqrt(data$Information))
  plot <- .ratingPrecisionPlot(data, FALSE)
  expect_equal(plot$scales$get_scales("linetype")$guide, "none")
  expect_equal(plot$guides$guides$colour$params$override.aes$linetype, c("solid", "dashed"))
  opts$precisionTheta <- .137
  opts$precisionPlanB <- ""
  other <- .ratingPrecisionData(fit, opts)
  expect_equal(other$Theta[other$reference], .137)
  expect_no_warning(ggplot2::ggplotGrob(.ratingPrecisionPlot(other, TRUE)))
  expect_true(all(diff(other$Theta) > 0))
  default <- .ratingPrecisionData(fit, list())
  expect_equal(default$Information[default$reference], tab$Information[2])
  for (bad in c("0", "1.5", "-1", "NA", "Inf"))
    expect_error(.ratingPrecisionPlan(fit, paste0("Rater\tCriterion\tCount\nR01\tContent\t", bad)), "whole number")
  expect_error(.ratingPrecisionPlan(fit, "Rater\tCriterion\tCount\nNEW\tContent\t1"), "calibrated levels")
  expect_error(.ratingPrecisionPlan(fit, "Rater\tCriterion\tWeight\nR01\tContent\t1"), "Count")
  expect_error(.ratingPrecisionPlan(fit, pastePlan(rbind(plan, plan[1, ]))), "Combine")
  expect_error(.ratingPrecisionData(fit, list(precisionTheta = NA_real_)), "reference ability")
  for (info in c(TRUE, FALSE)) {
    p <- .ratingPrecisionPlot(data, info)
    expect_equal(ggplot2::ggplot_build(p)$data[[1L]]$xintercept, 0)
    js <- jaspGraphs::convertGgplotToPlotly(p)
    expect_true(length(jsonlite::fromJSON(js, simplifyVector = FALSE)$data) >= 2L)
  }
})

test_that("unready models and invalid counts withhold only the affected outputs", {
  d <- read.csv(test_path("fixtures", "facets-jml-ratings.csv"))
  x <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = d, person = ~Person, rater = ~Rater,
    facets = ~Criterion, score = ~Score, specifyRange = TRUE, ratingMin = 1L, ratingMax = 6L,
    precisionCurve = TRUE, overlapMap = TRUE), quiet = TRUE, view = FALSE)$results
  expect_true("precision_reason" %in% names(x$precision$collection))
  expect_false("precision_curve" %in% names(x$precision$collection))
  expect_true("overlapMap_matrix" %in% names(x$overlapMap$collection))
  bad <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = d, person = ~Person, rater = ~Rater,
    facets = ~Criterion, score = ~Score, precisionCurve = TRUE, precisionCustom = TRUE,
    precisionPlanA = "Rater\tCriterion\tCount\n1\t1\t-2"), quiet = TRUE, view = FALSE)$results
  expect_true("precision_reason" %in% names(bad$precision$collection))
  expect_equal(bad$overview$data[[1L]]$readiness, "Ready")
})
