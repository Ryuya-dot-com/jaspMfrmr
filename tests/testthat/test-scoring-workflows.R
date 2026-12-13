# Exercise the same form bindings a user reaches after importing a scoring sheet.
writingResult <- function(data, ...) {
  jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = data, layout = "wide",
    person = ~Person, rater = ~Rater, responseId = ~EssayID, facets = ~Task,
    criteria = ~Content + Organization + Language, ...), quiet = TRUE, view = FALSE)$results
}

resultRows <- function(table) do.call(rbind, lapply(table$data, as.data.frame))

test_that("changing layout, row order and score origin preserves the fitted quantities", {
  wide <- writingResult(read.csv(rubricExample("rubric-wide.csv")), raterAgreement = TRUE)
  long <- read.csv(rubricExample("rubric-long.csv"))
  long <- long[rev(seq_len(nrow(long))), ]
  long$Score <- long$Score + 3
  shifted <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = long,
    person = ~Person, rater = ~Rater, responseId = ~EssayID, facets = ~Task + Criterion,
    score = ~Score, raterAgreement = TRUE, showAssignment = TRUE), quiet = TRUE, view = FALSE)$results
  expect_false(shifted$inputDetails$initCollapsed)
  expect_true(wide$inputDetails$initCollapsed)
  expect_equal(shifted$scoringSheet$data[[1]]$used, 44)
  expect_equal(shifted$overview$data[[1]]$minimum, 3)
  expect_equal(shifted$overview$data[[1]]$maximum, 6)
  baseline <- resultRows(wide$personDetails$collection$personDetails_personMeasures)
  changed <- resultRows(shifted$personDetails$collection$personDetails_personMeasures)
  changed <- changed[match(baseline$Person, changed$Person), ]
  expect_equal(changed$EAP, baseline$EAP, tolerance = 1e-6)
  expect_equal(changed$PosteriorSD, baseline$PosteriorSD, tolerance = 1e-6)
  expect_equal(changed$FairM, baseline$FairM + 3, tolerance = 1e-6)
  expect_equal(changed$ObsAvg, baseline$ObsAvg + 3)
  f <- resultRows(wide$modelDetails$collection$modelDetails_facetMeasures)
  g <- resultRows(shifted$modelDetails$collection$modelDetails_facetMeasures)
  same <- merge(f, g, by = c("Facet", "Level"))
  expect_equal(nrow(same), nrow(f))
  expect_equal(same$Estimate.x, same$Estimate.y, tolerance = 1e-6)
  expect_equal(same$ModelSE.x, same$ModelSE.y, tolerance = 1e-6)
  expect_equal(shifted$agreement$data, wide$agreement$data, tolerance = 1e-6)
})

test_that("changing direct work links changes agreement and overlap independently of severity", {
  w <- read.csv(rubricExample("rubric-wide.csv"))
  compare <- function(d, a = "R01", b = c("R02", "R03"))
    writingResult(d, compareRaters = TRUE, panelA = as.list(a), panelB = as.list(b), raterAgreement = TRUE)
  table <- compare(w)$panelContrast
  expect_true(any(grepl("interval includes zero", vapply(table$footnotes, "[[", "", "text"))))
  ref <- table$data[[1]]
  reverse <- compare(w, c("R02", "R03"), "R01")$panelContrast$data[[1]]
  expect_equal(c(reverse$Estimate, reverse$Lower, reverse$Upper), -c(ref$Estimate, ref$Upper, ref$Lower))
  expect_equal(reverse$SE, ref$SE)
  expect_equal(c(ref$SharedPersons, ref$SharedResponses), c(5, 2))

  missing <- w
  missing$EssayID[3] <- NA_character_
  known <- compare(missing)
  k <- known$panelContrast$data[[1]]
  expect_equal(k$SharedResponses, "Unknown (missing essay or recording ID)")
  expect_true(any(grepl("no work ID: 1", vapply(known$scoringSheet$footnotes, "[[", "", "text"))))
  counts <- lapply(known$inputDetails$collection$inputDetails_raterOverlap$data, "[[", "performances")
  expect_equal(sum(vapply(counts, function(x) identical(x$value, k$SharedResponses), logical(1))), 2L)
  expect_equal(Filter(function(x) identical(x$type, "integer"), counts)[[1]]$value, 1)
  expect_equal(known$agreement$data[[1]]$Pairs, 6)
  expect_equal(known$agreement$data[[1]]$ObservedExact, 1/6)
  w$EssayID <- paste(w$EssayID, w$Rater)
  separate <- compare(w)
  z <- separate$panelContrast$data[[1]]
  expect_equal(z$SharedResponses, 0)
  expect_match(separate$agreement$data[[1]]$reason, "No rating units")
  for (row in list(k, z))
    expect_equal(row[c("SharedPersons", "Estimate", "SE", "Lower", "Upper")],
                 ref[c("SharedPersons", "Estimate", "SE", "Lower", "Upper")])
})

test_that("disconnected and repeated assignments withhold unsupported estimates", {
  d <- mfrmr::load_mfrmr_data("example_core")
  d <- d[d$Criterion == d$Criterion[1], ]
  group <- as.integer(factor(d$Person)) %% 2L
  d$Rater <- paste(d$Rater, group)
  a <- d$Rater[which(group == 0)[1]]
  b <- d$Rater[which(group == 1)[1]]
  x <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = d, person = ~Person,
    rater = ~Rater, score = ~Score, compareRaters = TRUE, panelA = list(a), panelB = list(b),
    wrightMap = TRUE), quiet = TRUE, view = FALSE)$results
  row <- x$panelContrast$data[[1]]
  expect_equal(x$overview$data[[1]]$subsets, 2)
  expect_equal(row$SharedPersons, 0)
  expect_equal(row$SharedResponses, "Unknown (no essay or recording ID assigned)")
  expect_equal(unname(unlist(row[c("Estimate", "Lower", "Upper", "SE")])), rep("", 4))
  expect_match(row$Status, "disconnected groups")
  expect_null(x$wrightMap)
  expect_null(x$raterForest$collection$raterForest_plot1)

  w <- read.csv(rubricExample("rubric-wide.csv"))
  x <- writingResult(rbind(w, w[3, ]), compareRaters = TRUE, panelA = list("R01"),
                     panelB = list("R02"), wrightMap = TRUE)
  expect_true(any(grepl("repeated ratings: 2", vapply(x$scoringSheet$footnotes, "[[", "", "text"))))
  issues <- resultRows(x$inputDetails$collection$inputDetails_ratingIssues)
  expect_equal(sort(issues$source[issues$status == "Used (repeated cell)"]), rep(c(3, 16), each = 3))
  expect_match(x$panelContrast$data[[1]]$Status, "repeated ratings")
  expect_null(x$wrightMap)
})

test_that("all-missing and invalid scores lead to actionable results in each language", {
  w <- read.csv(rubricExample("rubric-wide.csv"))
  w[5:7] <- NA_real_
  audit <- writingResult(w, inspectOnly = TRUE, wrightMap = TRUE)
  expect_false(audit$inputDetails$initCollapsed)
  expect_null(audit$modelDetails)
  expect_equal(audit$scoringSheet$data[[1]]$omitted, 45)
  expect_equal(audit$scoringSheet$data[[1]]$used, 0)
  expect_null(audit[["error", exact = TRUE]])
  expect_null(audit$wrightMap)
  expect_false(audit$inputDetails$initCollapsed)

  for (language in c("en", "ja")) {
    localAnalysisLanguage(language)
    fit <- writingResult(w, wrightMap = TRUE)
    expect_true(fit$error)
    expect_match(fit$errorMessage, if (language == "en") "No complete finite rating rows" else "使用できる評定がありません")
    expect_null(fit$personDetails$collection$personDetails_personMeasures)
    expect_null(fit$wrightMap)
    saved <- writingResult(w, saveScores = TRUE, eapColumn = "StoredEAP", fairColumn = "StoredFairM")
    expect_null(saved[["error", exact = TRUE]])
    expect_equal(saved$scoreWarning$title, if (language == "en") "Person scores are unavailable" else "受験者の得点を算出できません")
    expect_true(all(c("eapColumn", "fairColumn") %in% names(saved)))
    expect_null(saved$personDetails$collection$personDetails_personMeasures)
    bad <- w
    bad$Language[6] <- 1.5
    invalid <- writingResult(bad)
    expect_true(invalid$error)
    expect_match(invalid$errorMessage, "Language")
    expect_match(invalid$errorMessage, "6")
  }
})

test_that("fixed-composite weights rescale SEM and preserve coefficients across the projection grid", {
  p <- read.csv(rubricExample("rubric-planning.csv"))
  p$Organization[1] <- NA_real_
  run <- function(data, weights, design) {
    jaspTools::runAnalysisSyntax(jaspMfrmr::generalizability(data = data, person = ~Person,
      rater = ~Rater, task = ~Task, criteria = ~Content + Organization + Language,
      design = design, customWeights = TRUE, weightCells = weights, customProjection = TRUE,
      taskTo = 4, raterTo = 3, planPlot = FALSE, variancePlot = FALSE), quiet = TRUE, view = FALSE)$results
  }
  weights <- function(x) paste(c("Criterion\tWeight", paste(names(p)[5:7], x, sep = "\t")), collapse = "\n")
  for (design in c("crossed", "nested")) {
    data <- p
    if (design == "nested") data$Rater <- paste(data$Task, data$Rater)
    base <- run(data, weights(c(.5, .3, .2)), design)
    scaled <- run(data, weights(c(1, .6, .4)), design)
    notes <- vapply(base$weights$footnotes, "[[", "", "text")
    expect_true(any(grepl("Complete scoring occasions: 179. Omitted occasions with a missing score or model ID: 1.", notes, fixed = TRUE)))
    expect_true(any(grepl("Sum of criterion weights: 1.", notes, fixed = TRUE)))
    expect_false(any(grepl("divide each weight", notes)))
    changed <- vapply(scaled$weights$footnotes, "[[", "", "text")
    expect_true(any(grepl("Sum of criterion weights: 2.", changed, fixed = TRUE)))
    expect_true(any(grepl("divide each weight", changed)))
    people <- if (design == "nested") "plan A: 2. In plan B: 2." else "plan A: 2. In plan B: 1."
    expect_true(any(grepl(people, vapply(base$plans$footnotes, "[[", "", "text"), fixed = TRUE)))
    b <- resultRows(base$projectionTable)
    s <- resultRows(scaled$projectionTable)
    expect_equal(nrow(b), 12)
    expect_equal(b$TotalRatingsPerPerson, b$Rater * b$Task)
    expect_equal(b[c("Task", "Rater", "G", "Phi")], s[c("Task", "Rater", "G", "Phi")])
    expect_equal(s$AbsSEM, 2 * b$AbsSEM)
    expect_equal(s$RelSEM, 2 * b$RelSEM)
    plans <- resultRows(base$plans)
    expect_equal(plans$Ratings, rep(6, 2))
  }
})

test_that("reused essay IDs across 600 people do not inflate same-work agreement", {
  w <- read.csv(rubricExample("rubric-wide.csv"))
  sheets <- lapply(seq_len(100), function(site) {
    w$Person <- paste(site, w$Person)
    w
  })
  x <- writingResult(do.call(rbind, sheets), raterAgreement = TRUE, categoryUse = TRUE)
  s <- x$scoringSheet$data[[1]]
  expect_equal(c(s$inputRows, s$cells, s$used, s$omitted), c(1500, 4500, 4400, 100))
  expect_equal(c(s$persons, s$performances, s$raters), c(600, 1200, 3))
  expect_equal(nrow(resultRows(x$personDetails$collection$personDetails_personMeasures)), 600)
  expect_equal(resultRows(x$inputDetails$collection$inputDetails_raterOverlap)$performances, rep(100, 3))
  expect_equal(x$agreement$data[[1]]$Pairs, 900)
  expect_equal(x$agreement$data[[1]]$ObservedExact, 1/9)
  expect_equal(sum(resultRows(x$categoryUse)$count), 4400)
})

test_that("severity advice follows the unrounded limits and respects withheld contrasts", {
  advice <- function(l, u, status = "provided")
    .ratingPanelInterpretation(data.frame(Status = status, Lower = l, Upper = u))
  expect_match(advice(.000001, 2), "A is more severe")
  expect_match(advice(-2, -.000001), "B is more severe")
  expect_match(advice(-1, 0), "includes zero")
  expect_match(advice(0, 1), "includes zero")
  expect_match(advice(NA, NA, "unidentified_contrast"), "link the panels")
  expect_null(advice(1, 1, "fixed_by_design"))
  expect_null(advice(1, 2, "inference_not_ready"))
  expect_null(advice(NA, 2))
})
