# Rebind the options in the distributed files, including their original version.
# runAnalysisSyntax also supports the jaspBase shipped with JASP Desktop 0.99.
replayExample <- function(file, change = list()) {
  path <- if (file.exists(file)) normalizePath(file) else
    system.file("examples", file, package = "jaspMfrmr", mustWork = TRUE)
  saved <- jaspSyntax::readAnalysisOptionsFromJaspFile(path, includeMeta = FALSE, isolated = FALSE)[[1L]]
  form <- switch(saved$name, ratingScale = "RatingScale.qml", generalizability = "Generalizability.qml")
  options <- utils::modifyList(saved$options, change)
  result <- jaspTools::runAnalysisSyntax(jaspFile = path, quiet = TRUE, view = FALSE,
    jaspBase::runWrappedAnalysis(saved$moduleName, saved$name, form, options, saved$moduleVersion, TRUE))
  expect_null(result$results$error)
  result$results
}

test_that("saved scoring layouts, plans and PCA groupings restore through the JASP form", {
  # Numerical expectations from makeTestsFromExamples(), restricted to results
  # that distinguish the saved options from the form defaults.
  long <- replayExample("many-facet-rating-scale.jasp")
  expect_equal(long$overview$data[[1]]$ratings, 768)
  expect_true(all(c("wrightMap", "categoryCurves") %in% names(long)))
  wide <- replayExample("rubric-wide.jasp")
  expect_equal(wide$scoringSheet$data[[1]]$used, 44)
  expect_equal(vapply(wide$.meta[1:4], "[[", "", "name"),
               c("scoringSheet", "overview", "facetMeasures", "separation"))
  expect_true(wide$inputDetails$initCollapsed)
  expect_true(wide$personDetails$initCollapsed)
  expect_equal(long$scoringSheet$data[[1]]$used, 768)
  expect_equal(length(wide$raterOverlap$data), 3)
  speaking <- replayExample("speaking-wide.jasp")
  expect_equal(speaking$overview$data[[1]]$ratings, 59)
  expect_equal(length(speaking$fairScores$data), 8)
  scoreColumns <- c("ObsCount", "ObsAvg", "FairM")
  expect_false(any(scoreColumns %in% names(speaking$personDetails$collection$personDetails_personMeasures$data[[1]])))
  expect_true(all(scoreColumns %in% names(speaking$fairScores$data[[1]])))
  expect_true(all(scoreColumns %in% names(wide$personDetails$collection$personDetails_personMeasures$data[[1]])))
  compare <- replayExample("rubric-comparisons.jasp")
  jaspTools::expect_equal_tables(compare$panelContrast$data,
    list("R01", "R02, R03", 1.24783615794736, -0.149802611441027, 0.713094108061569,
         5, 2, "Estimate available", 2.64547492733575))
  expect_equal(vapply(compare$referencePlan$data, "[[", numeric(1), "plan4"), c(.25, .75))
  pca <- replayExample("rubric-residual-pca.jasp")
  expect_true("Joint rating contexts" %in% vapply(pca$pcaSummary$data, "[[", "", "group"))
  plan <- replayExample("rubric-planning.jasp")
  jaspTools::expect_equal_tables(plan$plans$data,
    list(0.537683737125822, 0.787648042787756, "Available", 0.597339447486362,
         "Available", "A", 2, 6, 0.340039987328632, 1, 2, 0.58990285650856,
         0.787648042787756, "Available", 0.552064827918461, "Available", "B", 1, 6, 0.340039987328632, 2, 2))
})

test_that("the beta diagnostics use the fitted rating rows and declared rubric", {
  x <- replayExample("rating-diagnostics.jasp")
  expect_true(all(c("InfitMnSq", "OutfitMnSq", "ObsAvg", "FairM") %in% names(x$facetMeasures$data[[1]])))
  agreement <- x$agreement$data[[1]]
  expect_equal(agreement$Pairs, 9)
  expect_equal(agreement$ObservedExact, 1/9)
  expect_equal(agreement$ExpectedExact, 0.4826533, tolerance = 1e-6)
  expect_equal(sum(vapply(x$categoryUse$data, "[[", numeric(1), "count")), 44)
  expect_equal(length(x$separation$data), 4)
  expect_true("unexpected" %in% names(x))
})

test_that("legacy panel options and beta diagnostic columns survive reopening", {
  old <- replayExample(test_path("fixtures", "panel-comparison-0.1.0.jasp"))
  expect_equal(old$panelContrast$data[[1]]$Status, "Estimate available")
  expect_equal(old$referencePlan$data[[1]]$plan4, .25)
  path <- system.file("examples", "rating-diagnostics.jasp", package = "jaspMfrmr", mustWork = TRUE)
  data <- jaspSyntax::readDatasetFromJaspFile(path)
  x <- savedRubricAnalysis("rating-diagnostics.jasp")$results
  persons <- do.call(rbind, lapply(x$personDetails$collection$personDetails_personMeasures$data, as.data.frame))
  index <- match(as.character(data$Person), persons$Person)
  expect_false(anyNA(index))
  expect_equal(data$PersonEAP, persons$EAP[index])
  fair <- do.call(rbind, lapply(x$fairScores$data, as.data.frame))
  expect_equal(data$PersonFairM, fair$FairM[match(as.character(data$Person), fair$Person)])

  raters <- do.call(rbind, lapply(x$facetMeasures$data, as.data.frame))
  raters <- subset(raters, Facet == "Rater")
  r <- Filter(function(row) row$Facet == "Rater", x$separation$data)[[1L]]
  mse <- mean(raters$ModelSE^2)
  variance <- var(raters$Estimate)
  expect_equal(r$ModelSeparation, sqrt((variance - mse) / mse))
  expect_setequal(names(r$.footnotes), c("ModelReliability", "RealReliability"))
  expect_equal(r$ModelReliability, 1 - mse / variance)
  expect_equal(r$RealReliability, .6727364, tolerance = 1e-6)
  expect_equal(raters$InfitMnSq[1], .9573924, tolerance = 1e-6)
  expect_equal(raters$OutfitMnSq[1], .9580988, tolerance = 1e-6)
  empty <- Filter(function(row) row$level == "Language" && row$category == 0, x$categoryUse$data)
  expect_equal(empty[[1]]$count, 0)
})

test_that("unexpected ratings identify the original long-sheet row", {
  file <- "many-facet-rating-scale.jasp"
  x <- replayExample(file, list(unexpectedRatings = TRUE, raterAgreement = TRUE))
  flagged <- x$unexpected$data
  expect_gt(length(flagged), 0)
  residuals <- vapply(flagged, "[[", numeric(1), "residual")
  expect_true(all(abs(residuals) >= 2))
  expect_true(all(diff(abs(residuals)) <= 0))
  path <- system.file("examples", file, package = "jaspMfrmr", mustWork = TRUE)
  data <- jaspSyntax::readDatasetFromJaspFile(path)
  schema <- x$unexpected$schema$fields
  idFields <- Filter(function(field) startsWith(field$name, "field"), schema)
  expect_gt(length(idFields), 0)
  for (field in idFields) {
    row <- flagged[[1]]
    expect_equal(as.character(row[[field$name]]), as.character(data[[field$title]][row$source]))
  }
  expect_match(x$agreement$data[[1]]$reason, "Assign a (Rater|Performance) ID")
})

test_that("readiness codes become explanations in English and Japanese", {
  code <- "inference_not_ready/cross_subset_link_unverified"
  expect_equal(.ratingStatus(code), "Inference withheld; A difference across disconnected groups cannot be estimated")
  expect_equal(.ratingStatus("an_unrecognized_code"), "The engine could not verify this result")
  old <- Sys.getenv("LANGUAGE", unset = NA_character_)
  on.exit(if (is.na(old)) Sys.unsetenv("LANGUAGE") else Sys.setenv(LANGUAGE = old))
  Sys.setenv(LANGUAGE = "ja")
  expect_match(.ratingStatus(code), "非連結")
  expect_match(.ratingStatus("optimizer_not_converged"), "収束")
})

test_that("an unobserved endpoint retains category counts and explains withheld estimates", {
  x <- replayExample("rubric-wide.jasp", list(categoryUse = TRUE, specifyRange = TRUE,
    ratingMin = 0L, ratingMax = 4L))
  expect_null(x$personDetails$collection$personDetails_personMeasures)
  notes <- vapply(x$overview$footnotes, "[[", "", "text")
  expect_true(any(grepl("Unobserved categories prevent estimation of all thresholds", notes, fixed = TRUE)))
  expect_false(any(grepl("unobserved_step_category", notes, fixed = TRUE)))
  unused <- Filter(function(row) row$category == 4, x$categoryUse$data)
  expect_equal(length(unused), 3L)
  expect_true(all(vapply(unused, "[[", numeric(1), "count") == 0))
})

test_that("distributed case notes and software citations survive saving", {
  for (name in c("rubric-wide", "rubric-comparisons", "rating-diagnostics", "rubric-planning", "rubric-jml")) {
    a <- savedRubricAnalysis(paste0(name, ".jasp"))
    note <- a$userdata$firstNote
    expect_true(note$visible)
    expect_match(note$text, "[A-Za-z]{4}")
    expect_match(note$text, "[ぁ-ん]")
    refs <- unlist(a$results$citation)
    expect_true(any(grepl("JASP module version 0.1.0", refs, fixed = TRUE)))
    expect_true(any(grepl("R package version 0.4.1", refs, fixed = TRUE)))
  }
})

test_that("the JML example restores its estimator, common plan and saved scores", {
  x <- replayExample("rubric-jml.jasp")
  person <- x$personDetails$collection$personDetails_personMeasures$data[[1]]
  expect_equal(person$Person, "P01")
  expect_equal(person$Estimate, -2.4444509, tolerance = 1e-6)
  expect_equal(person$ModelSE, .8730127, tolerance = 1e-6)
  expect_null(person$EAP)
  expect_true(all(c("InfitMnSq", "OutfitMnSq") %in% names(person)))
  panel <- x$panelContrast$data[[1]]
  expect_equal(panel$Estimate, 1.533624, tolerance = 1e-6)
  expect_equal(panel$JMLInformativeSharedPersons, 5)
  fair <- x$fairScores$data[[1]]
  expect_equal(fair$Estimate, 1.1795822, tolerance = 1e-6)
  expect_equal(fair$Uncertainty, "Conditional normal interval for the person measure")
  saved <- jaspSyntax::readDatasetFromJaspFile(rubricExample("rubric-jml.jasp"))
  expect_equal(saved$PersonJML[1], person$Estimate)
  expect_equal(saved$PersonFairM[1], fair$FairM)
  expect_true("wrightMap" %in% names(x))
})

test_that("the writing bias example restores its nine JML cell tests", {
  x <- replayExample("rubric-bias.jasp")
  rows <- x$raterCriterionBias$data
  expect_length(rows, 9L)
  expect_equal(sum(vapply(rows, "[[", numeric(1), "ObsCount")), 44)
  cell <- Filter(function(row) row$LevelA == "R01" && row$LevelB == "Language", rows)[[1L]]
  expect_equal(cell$BiasSize, 1.714502, tolerance = 1e-6)
  expect_equal(cell$ObsExpAvg, -.3674593, tolerance = 1e-6)
  expect_equal(cell$pAdj, 1)
  expect_match(savedRubricAnalysis("rubric-bias.jasp")$userdata$firstNote$text, "全9組")
})

test_that("one hundred raters have one severity point each on a common scale", {
  x <- replayExample("rater-severity-100.jasp")
  pages <- x$raterForest$collection
  pages <- Filter(function(item) !is.null(item$editOptions), pages)
  expect_length(pages, 4L)
  expect_null(x$panelContrast)
  expect_equal(x$overview$data[[1L]]$ratings, 2400)
  raters <- Filter(function(row) row$Facet == "Rater", x$facetMeasures$data)
  measures <- vapply(raters, "[[", numeric(1), "Estimate")
  names(measures) <- vapply(raters, "[[", "", "Level")
  se <- vapply(raters, "[[", numeric(1), "ModelSE")
  expected <- range(0, measures - qnorm(.975) * se, measures + qnorm(.975) * se)
  ids <- character()
  for (page in pages) {
    axes <- page$editOptions
    idsOnPage <- rev(unlist(axes$yAxis$settings$labels, use.names = FALSE))
    expect_length(idsOnPage, 25L)
    ids <- c(ids, idsOnPage)
    expect_equal(unlist(axes$xAxis$settings$limits, use.names = FALSE), unname(expected), tolerance = 1e-8)
  }
  expect_identical(sort(ids), sprintf("R%03d", 1:100))
  expect_true(all(diff(measures[ids]) < 1e-9))
})

test_that("severity plots follow the rater role and remain independent of planned contrasts", {
  off <- replayExample("rubric-comparisons.jasp", list(raterForest = FALSE))
  expect_null(off$raterForest)
  expect_equal(off$panelContrast$data[[1L]]$Estimate, 1.2478362, tolerance = 1e-6)
  legacy <- replayExample(test_path("fixtures", "panel-comparison-0.1.0.jasp"))
  expect_true(any(vapply(legacy$raterForest$collection, function(p) !is.null(p$editOptions), logical(1))))
  noRole <- savedRubricAnalysis("many-facet-rating-scale.jasp")
  expect_null(noRole$results$raterForest)
})
