test_that("saved JASP scores and panel uncertainty match the pinned R engine", {
  example <- function(file) system.file("examples", file, package = "jaspMfrmr")
  sheet <- read.csv(example("rubric-long.csv"))
  fit <- suppressWarnings(mfrmr::fit_mfrm(sheet, "Person", c("Rater", "Task", "Criterion"),
                                          "Score", method = "MML"))
  saved <- unz(example("rubric-comparisons.jasp"), "analyses.json", open = "r")
  on.exit(close(saved))
  analysis <- jsonlite::fromJSON(paste(readLines(saved, warn = FALSE), collapse = "\n"),
                                 simplifyVector = FALSE)$analyses[[1L]]
  rows <- function(key) do.call(rbind, lapply(analysis$results[[key]]$data, as.data.frame))
  intervalHeaders <- c(fairScores = "Conditional 95% interval for the common-plan mean",
                       panelContrast = "95% Wald interval for A minus B (logits)")
  for (table in names(intervalHeaders)) {
    fields <- analysis$results[[table]]$schema$fields
    grouped <- Filter(function(field) !is.null(field$overTitle), fields)
    expect_equal(vapply(grouped, "[[", "", "name"), c("Lower", "Upper"))
    expect_equal(vapply(grouped, "[[", "", "overTitle"), rep(intervalHeaders[[table]], 2))
  }
  plan <- data.frame(Rater = c("R01", "R02"), Task = c("Essay A", "Essay B"),
                     Criterion = c("Content", "Language"), Weight = c(1, 3))
  expect_equal(.ratingReferencePlan(fit, analysis$options), plan)
  observed <- unique(sheet[!is.na(sheet$Score), c("Rater", "Task", "Criterion")])
  observed$Weight <- 1
  expect_equal(.ratingReferencePlan(fit, list(planMode = "observed")), observed, ignore_attr = TRUE)
  ref <- mfrmr::fair_average_table(fit, facets = "Person", reference_plan = plan, fair_se = TRUE)
  fair <- rows("fairScores")
  expect_equal(fair$Person, ref$reference_scores$Person)
  for (key in c("ObsCount", "ObsAvg", "FairM"))
    expect_equal(fair[[key]], ref$stacked[[key]], tolerance = 1e-6)
  expect_equal(fair$Uncertainty, .ratingStatus(ref$reference_scores$Uncertainty))
  for (key in c("Estimate", "Lower", "Upper"))
    expect_equal(fair[[key]], ref$reference_scores[[key]], tolerance = 1e-6)
  expect_equal(rows("referencePlan")$plan4, c(0.25, 0.75))

  weights <- c(R01 = 1, R02 = -0.5, R03 = -0.5)
  direct <- mfrmr::mfrm_contrasts(fit, list(panel = weights), facet = "Rater",
                                  response_id = "EssayID")$estimates
  comparison <- rows("panelContrast")
  expect_equal(comparison$Status, .ratingStatus(direct$Status))
  for (key in c("Estimate", "SE", "Lower", "Upper", "SharedPersons", "SharedResponses"))
    expect_equal(comparison[[key]], direct[[key]], tolerance = 1e-6)
  raters <- names(weights)
  V <- vcov(fit, facet = "Rater")[raters, raters]
  expect_equal(comparison$SE, sqrt(drop(weights %*% V %*% weights)), tolerance = 1e-6)
  reverse <- .ratingPanelContrast(fit, "Rater", "EssayID", raters[-1], raters[1])
  expect_equal(c(reverse$Lower, reverse$Estimate, reverse$Upper),
               -c(direct$Upper, direct$Estimate, direct$Lower), tolerance = 1e-6)
  pair <- .ratingPanelContrast(fit, "Rater", "EssayID", "R01", "R02")
  expect_equal(c(pair$SharedPersons, pair$SharedResponses), c(4, 1))
  unknown <- .ratingPanelContrast(fit, "Rater", NULL, "R01", "R02")
  expect_true(is.na(unknown$SharedResponses))
  expect_equal(unknown$Estimate, pair$Estimate)
  expect_error(.ratingPanelContrast(fit, "Rater", NULL, "R01", "R01"), "only one side")
  expect_error(.ratingPanelContrast(fit, "Rater", NULL, "R01", "R00"), "No calibrated")
  expect_error(.ratingPanelContrast(fit, "Rater", NULL, character(), "R01"), "on each side")
})

test_that("pasted plans preserve facet IDs and reject inconsistent widths", {
  parse <- function(text) .ratingReferencePlan(list(encoding = list(base_facets = "評価者")),
    list(planMode = "custom", planCells = text))
  expect_equal(parse("評価者\tWeight\n001\t3\nNA\t1"),
               data.frame(評価者 = c("001", "NA"), Weight = c(3, 1)))
  expect_error(parse("Rater\tWeight\nextra\tR01\t1"), "same number")
  expect_error(parse(" "), "Paste")
})

test_that("an unweighted reference plan keeps WeightGroup as a facet", {
  d <- read.csv(rubricExample("rubric-wide.csv"))
  names(d)[names(d) == "Task"] <- "WeightGroup"
  o <- list(layout = "wide", person = "Person", rater = "Rater", facets = "WeightGroup",
    responseId = "EssayID", criteria = c("Content", "Organization", "Language"))
  f <- .ratingScaleFit(d, o)$fit
  for (spec in list(list(planMode = "observed"),
                    list(planMode = "custom", planCells = "Rater\tWeightGroup\tCriterion\nR01\tEssay A\tContent"))) {
    plan <- .ratingReferencePlan(f, spec)
    result <- mfrmr::fair_average_table(f, facets = "Person", reference_plan = plan)
    expect_equal(result$reference_plan$NormalizedWeight, rep(1/nrow(plan), nrow(plan)))
    expect_true(all(is.finite(result$reference_scores$Estimate)))
  }
})
