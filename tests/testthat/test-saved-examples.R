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
               c("scoringSheet", "overview", "raterForest", "wrightMap"))
  expect_true(wide$modelDetails$initCollapsed)
  expect_true(wide$inputDetails$initCollapsed)
  expect_true(wide$personDetails$initCollapsed)
  expect_equal(long$scoringSheet$data[[1]]$used, 768)
  expect_equal(length(wide$inputDetails$collection$inputDetails_raterOverlap$data), 3)
  speaking <- replayExample("speaking-wide.jasp")
  expect_equal(speaking$overview$data[[1]]$ratings, 59)
  expect_equal(length(speaking$fairScores$data), 8)
  scoreColumns <- c("ObsCount", "ObsAvg", "FairM")
  expect_false(any(scoreColumns %in% names(speaking$personDetails$collection$personDetails_personMeasures$data[[1]])))
  expect_true(all(scoreColumns %in% names(speaking$fairScores$data[[1]])))
  expect_true(all(scoreColumns %in% names(wide$personDetails$collection$personDetails_personMeasures$data[[1]])))
  compare <- replayExample("rubric-comparisons.jasp")
  expect_equal(vapply(compare$.meta[1:5], "[[", "", "name"),
               c("scoringSheet", "overview", "panelContrast", "fairScores", "referencePlan"))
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
  expect_true(all(c("InfitMnSq", "OutfitMnSq", "ObsAvg", "FairM") %in% names(x$modelDetails$collection$modelDetails_facetMeasures$data[[1]])))
  agreement <- x$agreement$data[[1]]
  expect_equal(agreement$Pairs, 9)
  expect_equal(agreement$ObservedExact, 1/9)
  expect_equal(agreement$ExpectedExact, 0.4826533, tolerance = 1e-6)
  expect_equal(sum(vapply(x$categoryUse$data, "[[", numeric(1), "count")), 44)
  expect_equal(length(x$modelDetails$collection$modelDetails_separation$data), 4)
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

  raters <- do.call(rbind, lapply(x$modelDetails$collection$modelDetails_facetMeasures$data, as.data.frame))
  raters <- subset(raters, Facet == "Rater")
  r <- Filter(function(row) row$Facet == "Rater", x$modelDetails$collection$modelDetails_separation$data)[[1L]]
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
  expect_match(x$agreement$data[[1]]$reason, "Assign (a Rater|an essay or recording) ID")
})

test_that("readiness codes become explanations in English and Japanese", {
  code <- "inference_not_ready/cross_subset_link_unverified"
  expect_equal(.ratingStatus(code), "Inference withheld; A difference across disconnected groups cannot be estimated")
  expect_equal(.ratingStatus("an_unrecognized_code"), "The engine could not verify this result")
  localMessageLanguage("ja")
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

test_that("saved examples open with single-language results and retain their software citations", {
  examples <- list.files(rubricExample(""), pattern = "\\.jasp$")
  expect_true(length(examples) > 0L)
  for (name in examples) {
    a <- savedRubricAnalysis(name)
    expect_null(a$userdata$firstNote)
    path <- rubricExample(name)
    html <- readLines(unz(path, "index.html"), warn = FALSE, encoding = "UTF-8")
    expect_false(any(grepl("[ぁ-ん]", html)))
    refs <- unlist(a$results$citation)
    expect_true(any(grepl(paste("JASP module version", utils::packageVersion("jaspMfrmr")), refs, fixed = TRUE)))
    expect_true(any(grepl(paste("R package version", utils::packageVersion("mfrmr")), refs, fixed = TRUE)))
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
  expect_false(any(c("biasHeatmap", "biasContrasts", "biasRatings") %in% names(x)))
  rows <- x$raterCriterionBias$data
  expect_length(rows, 9L)
  expect_equal(sum(vapply(rows, "[[", numeric(1), "ObsCount")), 44)
  cell <- Filter(function(row) row$LevelA == "R01" && row$LevelB == "Language", rows)[[1L]]
  expect_equal(cell$BiasSize, 1.714502, tolerance = 1e-6)
  expect_equal(cell$ObsExpAvg, -.3674593, tolerance = 1e-6)
  expect_equal(cell$pAdj, 1)
  guide <- system.file("help", "ratingScale_ja.md", package = "jaspMfrmr", mustWork = TRUE)
  expect_true(any(grepl("全9組", readLines(guide, encoding = "UTF-8"), fixed = TRUE)))
})

test_that("one hundred raters have one severity point each on a common scale", {
  x <- replayExample("rater-severity-100.jasp")
  pages <- x$raterForest$collection
  pages <- Filter(function(item) !is.null(item$editOptions), pages)
  expect_length(pages, 4L)
  expect_null(x$panelContrast)
  expect_equal(x$overview$data[[1L]]$ratings, 2400)
  raters <- Filter(function(row) row$Facet == "Rater", x$modelDetails$collection$modelDetails_facetMeasures$data)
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
    index <- match(idsOnPage, names(measures))
    d <- data.frame(Level = idsOnPage, Estimate = unname(measures[index]), Fixed = FALSE,
                    ObsCount = vapply(raters[index], "[[", numeric(1), "ObsCount"))
    d$Lower <- d$Estimate - qnorm(.975) * se[index]
    d$Upper <- d$Estimate + qnorm(.975) * se[index]
    panel <- ggplot2::ggplot_build(.ratingForestPlot(d, expected))$layout$panel_params[[1L]]
    labels <- panel$y.sec$get_labels()[match(idsOnPage, panel$y$get_labels())]
    values <- t(vapply(strsplit(labels, "[^0-9.-]+"), function(x) as.numeric(x[nzchar(x)]), numeric(4)))
    expect_equal(unname(values), unname(round(as.matrix(d[c("ObsCount", "Estimate", "Lower", "Upper")]), 2)))
    expect_equal(unlist(axes$xAxis$settings$limits, use.names = FALSE), unname(expected), tolerance = 1e-8)
  }
  expect_identical(sort(ids), sprintf("R%03d", 1:100))
  expect_true(all(diff(measures[ids]) < 1e-9))
})

test_that("severity plots follow the rater role and remain independent of planned contrasts", {
  off <- replayExample("rubric-comparisons.jasp", list(raterForest = FALSE))
  expect_null(off$raterForest)
  expect_false(off$modelDetails$initCollapsed)
  expect_equal(off$panelContrast$data[[1L]]$Estimate, 1.2478362, tolerance = 1e-6)
  legacy <- replayExample(test_path("fixtures", "panel-comparison-0.1.0.jasp"))
  expect_true(any(vapply(legacy$raterForest$collection, function(p) !is.null(p$editOptions), logical(1))))
  noRole <- savedRubricAnalysis("many-facet-rating-scale.jasp")
  expect_null(noRole$results$raterForest)
})

test_that("saved criterion models restore their estimator, thresholds and discrimination", {
  ratings <- mfrmr::load_mfrmr_data("example_core")
  for (model in c("PCM", "GMFRM")) {
    method <- if (model == "PCM") "JML" else "MML"
    file <- paste0("criterion-", tolower(model), ".jasp")
    saved <- savedRubricAnalysis(file)
    expect_identical(saved$options$measurementModel, model)
    expect_identical(saved$options$estimationMethod, method)
    expect_identical(saved$options$modelCriterion$value, "Criterion")
    x <- replayExample(file)
    direct <- mfrmr::fit_mfrm(ratings, "Person", c("Rater", "Criterion"), "Score", model = model,
      method = method, step_facet = "Criterion", slope_facet = if (model == "GMFRM") "Criterion",
      rating_min = 1L, rating_max = 4L)
    expect_equal(vapply(x$modelDetails$collection$modelDetails_thresholds$data, "[[", "", "ScaleLevel"), direct$steps$ScaleLevel)
    for (key in c("Estimate", "ModelSE"))
      expect_equal(vapply(x$modelDetails$collection$modelDetails_thresholds$data, "[[", numeric(1), key), direct$steps[[key]], tolerance = 1e-7)
    if (model == "GMFRM") {
      for (key in c("Estimate", "ModelSE"))
        expect_equal(vapply(x$modelDetails$collection$modelDetails_criterionSlopes$data, "[[", numeric(1), key), direct$slopes[[key]], tolerance = 1e-7)
    } else expect_null(x$modelDetails$collection$modelDetails_criterionSlopes)
  }
  focus <- replayExample("criterion-gmfrm.jasp", list(shownCriterion = "Content"))
  expect_equal(vapply(focus$modelDetails$collection$modelDetails_thresholds$data, "[[", "", "ScaleLevel"), rep("Content", 3))
  expect_length(focus$modelDetails$collection$modelDetails_criterionSlopes$data, 4L)
})

test_that("a wide PCM keeps the declared categories and identifies the affected criterion", {
  x <- replayExample("rubric-wide.jasp", list(measurementModel = "PCM", categoryUse = TRUE,
    shownWideCriterion = "Language", categoryCurves = TRUE))
  expect_equal(x$overview$data[[1]]$readiness, "Review required")
  expect_equal(vapply(x$modelDetails$collection$modelDetails_thresholds$data, "[[", "", "ScaleLevel"), rep("Language", 3))
  notes <- vapply(x$modelDetails$collection$modelDetails_thresholds$footnotes, "[[", "", "text")
  expect_true(any(grepl("Language: no ratings in declared categories 0.", notes, fixed = TRUE)))
  expect_null(x$categoryCurves)
  expect_null(x$personDetails)
})

test_that("wide column selection changes the displayed criterion and preserves the GMFRM calibration", {
  d <- mfrmr::load_mfrmr_data("example_core")[c("Person", "Rater", "Criterion", "Score")]
  wide <- reshape(d, idvar = c("Person", "Rater"), timevar = "Criterion", direction = "wide")
  names(wide) <- sub("^Score[.]", "", names(wide))
  x <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = wide, layout = "wide",
    measurementModel = "GMFRM", person = ~Person, rater = ~Rater,
    criteria = ~Accuracy + Content + Language + Organization, shownWideCriterion = "Accuracy",
    categoryCurves = TRUE, wrightMap = TRUE, fairAverage = TRUE, commonPlan = TRUE,
    categoryUse = TRUE, unexpectedRatings = TRUE, raterCriterionBias = TRUE),
    quiet = TRUE, view = FALSE)$results
  expect_null(x$error)
  expect_equal(vapply(x$modelDetails$collection$modelDetails_thresholds$data, "[[", "", "ScaleLevel"), rep("Accuracy", 3))
  expect_equal(x$modelDetails$collection$modelDetails_criterionSlopes$data[[1]]$Estimate, .9137136, tolerance = 1e-6)
  expect_length(x$modelDetails$collection$modelDetails_criterionSlopes$data, 4L)
  expect_true(all(c("fairScores", "raterForest", "unexpected", "categoryCurves", "wrightMap") %in% names(x)))
  expect_true(all(vapply(x$modelDetails$collection$modelDetails_thresholds$footnotes, function(note)
    !grepl("below the preceding", note$text, fixed = TRUE), logical(1))))
})

test_that("the R script is opt-in and follows the saved form settings", {
  original <- replayExample("criterion-gmfrm.jasp")
  expect_null(original$modelScript)
  enabled <- replayExample("criterion-gmfrm.jasp", list(showRScript = TRUE))
  expect_match(enabled$modelScript$text, "mfrmr::fit_mfrm", fixed = TRUE)
  expect_match(enabled$modelScript$text, "GMFRM", fixed = TRUE)
  expect_match(enabled$modelScript$text, "fit$slopes", fixed = TRUE)
  inspect <- replayExample("criterion-gmfrm.jasp", list(showRScript = TRUE, inspectOnly = TRUE))
  expect_null(inspect$modelScript)
  planning <- replayExample("rubric-planning.jasp", list(showRScript = TRUE))
  expect_match(planning$modelScript$text, "mfrmr::mfrm_g_study", fixed = TRUE)
  expect_match(planning$modelScript$text, "mfrmr::mfrm_d_study", fixed = TRUE)
})

test_that("fixed locations and shared work are exposed separately by the JASP form", {
  opts <- list(useAnchors = TRUE, anchorCells = "Facet\tLevel\tAnchor\nRater\tR01\t0.25\nCriterion\tContent\t-0.4",
               showRScript = TRUE, showPanelLinks = TRUE)
  x <- replayExample("rubric-comparisons.jasp", opts)
  expect_equal(vapply(x$anchorLocations$data, "[[", numeric(1), "Anchor"), c(.25, -.4))
  expect_setequal(vapply(x$panelLinks$data, "[[", "", "work"), c("E03", "E07"))
  fixed <- Filter(function(row) row$LocationSource == "Fixed", x$modelDetails$collection$modelDetails_facetMeasures$data)
  expect_setequal(vapply(fixed, "[[", "", "Level"), c("R01", "Content"))
  expect_equal(x$panelContrast$data[[1]]$SharedPersons, 5)
  expect_match(x$modelScript$text, "anchors = anchors", fixed = TRUE)
  inspect <- replayExample("rubric-comparisons.jasp", list(inspectOnly = TRUE, showPanelLinks = TRUE))
  expect_length(inspect$panelLinks$data, 2)
  expect_null(inspect$anchorLocations)
  expect_null(inspect$overview)
})

test_that("a rater difference determined by two anchors has no estimated interval", {
  x <- replayExample("rubric-comparisons.jasp", list(useAnchors = TRUE, anchorCells =
    "Facet\tLevel\tAnchor\nRater\tR01\t0.25\nRater\tR02\t-0.1", panelB = "R02"))
  row <- x$panelContrast$data[[1L]]
  expect_equal(row$Estimate, .35)
  expect_equal(row$Status, .ratingStatus("fixed_by_design"))
  expect_false(is.numeric(row$Lower) && is.finite(row$Lower))
  expect_match(x$raterForest$collection$raterForest_guide$text, "Open diamonds")
  expect_match(x$raterForest$collection$raterForest_guide$text, "R01")
  expect_null(x$raterForest$collection$raterForest_missing)
})

test_that("the form displays known abilities and conditional panel refits", {
  opts <- list(estimationMethod = "JML", useAnchors = TRUE, showRScript = TRUE,
    anchorCells = "Facet\tLevel\tAnchor\nPerson\tP02\t-0.5\nPerson\tP04\t1",
    benchmarkSensitivity = TRUE)
  saved <- savedRubricAnalysis("benchmark-abilities.jasp")
  expect_true(saved$options$benchmarkSensitivity)
  expect_true(saved$options$useAnchors)
  x <- replayExample("benchmark-abilities.jasp")
  expect_equal(x$benchmarkSensitivity$data, saved$results$benchmarkSensitivity$data, tolerance = 1e-7)
  expect_identical(x$modelScript$text, saved$results$modelScript$text)
  fixed <- Filter(function(row) row$LocationSource == "Fixed",
    x$personDetails$collection$personDetails_personMeasures$data)
  expect_equal(vapply(fixed, "[[", "", "Person"), c("P02", "P04"))
  expect_equal(vapply(fixed, "[[", numeric(1), "Estimate"), c(-.5, 1))
  expect_true(all(vapply(fixed, function(row) !is.numeric(row$ModelSE), logical(1))))
  rows <- x$benchmarkSensitivity$data
  expect_equal(vapply(rows, "[[", numeric(1), "RemainingAnchors"), c(2, 1, 1))
  expect_equal(rows[[1]]$Estimate, x$panelContrast$data[[1]]$Estimate)
  expect_equal(rows[[2]]$Change, rows[[2]]$Estimate - rows[[1]]$Estimate)
  expect_match(x$modelScript$text, "mfrmr::mfrm_anchor_sensitivity", fixed = TRUE)
  opts$benchmarkSensitivity <- FALSE
  expect_null(replayExample("rubric-comparisons.jasp", opts)$benchmarkSensitivity)
  opts$benchmarkSensitivity <- TRUE
  opts$measurementModel <- "PCM"
  boundary <- replayExample("rubric-comparisons.jasp", opts)
  expect_length(boundary$benchmarkSensitivity$data, 3)
  expect_false(is.numeric(boundary$benchmarkSensitivity$data[[1]]$Estimate))
  expect_equal(boundary$benchmarkSensitivity$data[[1]]$Status, boundary$panelContrast$data[[1]]$Status)
})

test_that("the benchmark table identifies the reference calibration in Japanese", {
  localAnalysisLanguage("ja")
  x <- replayExample("benchmark-abilities.jasp")
  expect_equal(x$benchmarkSensitivity$title, "固定した能力値を1件ずつ解除したときの班間差")
  expect_equal(x$inputDetails$collection$inputDetails_sharedPerformances$title, "複数の評価者が採点した答案・録音")
  expect_equal(x$benchmarkSensitivity$data[[1]]$ReleasedID, "解除なし（元の較正）")
  expect_equal(x$benchmarkSensitivity$data[[2]]$ReleasedID, "P02")
  facets <- vapply(x$modelDetails$collection$modelDetails_separation$data, "[[", "", "Facet")
  expect_setequal(facets, c("Person", "Task", "Rater", "観点"))
})

test_that("Japanese result tables and the variance plot translate generated labels", {
  localAnalysisLanguage("ja")
  g <- replayExample("start/rubric-planning.jasp")
  expect_equal(vapply(g$.meta, "[[", "", "name"), c("plans", "weights", "planFigure", "gDetails"))
  expect_true(g$gDetails$initCollapsed)
  expect_identical(g$gDetails$title, "G-Study の詳細（実際の採点割当・分散成分）")
  expect_identical(g$gDetails$collection$gDetails_components$title, "G-Study の分散成分")
  expect_identical(g$plans$title, "D-Study の採点計画")
  components <- vapply(g$gDetails$collection$gDetails_components$data, "[[", "", "Component")
  expect_true(all(c("受験者", "課題", "評価者") %in% components))
  axes <- g$gDetails$collection$gDetails_varianceFigure$editOptions
  expect_identical(axes$xAxis$settings$title, "全分散に占める割合（%）")
  expect_setequal(unlist(axes$yAxis$settings$labels), components)
  r <- replayExample("benchmark-abilities.jasp", list(measurementModel = "PCM"))
  details <- vapply(r$benchmarkSensitivity$data[-1L], "[[", "", "Detail")
  expect_true(all(grepl("有限の推定値", details)))
  expect_null(r$modelDetails$collection$modelDetails_separation)
})

test_that("starters preserve each example's data and settings and calculate on opening", {
  directory <- dirname(rubricExample("rubric-wide.jasp"))
  files <- list.files(directory, pattern = "[.]jasp$")
  expect_setequal(list.files(file.path(directory, "start")), files)
  for (file in files) {
    path <- file.path("start", file)
    for (example in c(file, path)) {
      savedJson <- readLines(unz(rubricExample(example), "analyses.json"), warn = FALSE, encoding = "UTF-8")
      document <- jsonlite::fromJSON(paste(savedJson, collapse = "\n"), simplifyVector = FALSE)
      expect_identical(document$autoSaveDescription, "")
    }
    starter <- savedRubricAnalysis(path)
    saved <- savedRubricAnalysis(file)
    expect_identical(starter$options, saved$options)
    expect_identical(starter$columns, saved$columns)
    expect_identical(starter$status, "empty")
    expect_null(starter$results)
    expect_false(any(startsWith(utils::unzip(rubricExample(path), list = TRUE)$Name, "resources/")))
  }
  x <- replayExample("start/rubric-wide.jasp")
  expect_equal(x$overview$title, "Model summary")
  expect_equal(x$inputDetails$collection$inputDetails_sharedPerformances$title, "Essays or recordings scored by multiple raters")
  expect_equal(x$overview$data[[1L]]$ratings, 44)
})

test_that("Japanese residual PCA plots translate axis titles and the generated criterion", {
  localAnalysisLanguage("ja")
  r <- replayExample("start/rubric-residual-pca.jasp")
  expect_setequal(vapply(r$pcaSummary$data, "[[", "", "group"),
    c("Rater", "Task", "観点", "採点条件の組合せ別"))
  expect_equal(r$pcaPlot2$editOptions$yAxis$settings$title, "Task")
  expect_equal(r$pcaPlot3$editOptions$yAxis$settings$title, "観点")
  expect_equal(r$pcaPlot3$editOptions$xAxis$settings$title, "第1残差対比の負荷量")
})
