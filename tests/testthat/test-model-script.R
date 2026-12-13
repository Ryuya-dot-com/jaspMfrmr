runPrintedScript <- function(lines, data) {
  csv <- tempfile(fileext = ".csv")
  on.exit(unlink(csv))
  utils::write.csv(data, csv, row.names = FALSE, na = "", fileEncoding = "UTF-8")
  env <- new.env(parent = globalenv())
  env$file.choose <- function() csv
  invisible(utils::capture.output(eval(parse(text = lines), env)))
  env
}

test_that("R scripts reproduce the calibration from the original CSV in both layouts", {
  d <- mfrmr::load_mfrmr_data("example_core")[c("Person", "Rater", "Criterion", "Score")]
  unusual <- "Judge & \"team\" <A>"
  names(d)[2] <- unusual
  # Preserve leading zeros and a literal NA label when CSV columns are imported.
  d$Person <- sprintf("%03d", as.integer(factor(d$Person)))
  d[[unusual]] <- as.character(d[[unusual]])
  d[[unusual]][d[[unusual]] == d[[unusual]][1L]] <- "NA"
  # An incomplete but otherwise valid rating must be omitted in both analyses.
  extra <- d[1L, ]
  extra$Person <- "  "
  d <- rbind(d, extra)
  for (model in c("RSM", "PCM", "GMFRM")) {
    o <- list(person = "Person", facets = c(unusual, "Criterion"), score = "Score",
      modelCriterion = "Criterion", measurementModel = model, specifyRange = TRUE,
      ratingMin = 1L, ratingMax = 4L, estimationMethod = if (model == "PCM") "JML" else "MML")
    ref <- .ratingScaleFit(d, o)$fit
    csv <- d
    csv$Comment <- seq_len(nrow(d))
    expect_warning(replayed <- runPrintedScript(.ratingModelScript(ref, o), csv), "Omitted 1 rating row")
    expect_setequal(names(replayed$ratings), names(d))
    result <- replayed$fit
    expect_equal(result$steps, ref$steps, tolerance = 1e-7)
    expect_equal(as.data.frame(result, component = "person"), as.data.frame(ref, component = "person"), tolerance = 1e-7)
    if (model == "GMFRM") expect_equal(result$slopes, ref$slopes, tolerance = 1e-7)
  }
  w <- utils::read.csv(rubricExample("rubric-wide.csv"))
  names(w)[1] <- "Criterion"
  o <- list(layout = "wide", person = "Criterion", rater = "Rater", facets = "Task",
    responseId = "EssayID", criteria = c("Content", "Organization", "Language"))
  ref <- .ratingScaleFit(w, o)$fit
  expect_warning(replayed <- runPrintedScript(.ratingModelScript(ref, o), w), "Omitted 1 rating row")
  result <- replayed$fit
  expect_equal(result$steps, ref$steps, tolerance = 1e-7)
  expect_identical(result$encoding$base_facets, ref$encoding$base_facets)
})

test_that("R scripts preserve G-study occasions, weights, nesting and plan order", {
  w <- mfrmr::load_mfrmr_data("example_gtheory_nested")
  w$Organization[1L] <- NA_real_
  w$Performance <- seq_len(nrow(w))
  roles <- list(person = "Person", rater = "Rater", task = "Task", responseId = "Performance",
    design = "nested", customWeights = TRUE, weightCells = "Criterion\tWeight\nOrganization\t2\nContent\t0.5",
    ratersA = 1L, ratersB = 2L, tasksA = 2L, tasksB = 1L)
  wide <- c(roles, list(layout = "wide", facets = "Task", criteria = c("Content", "Organization")))
  long <- c(roles, list(layout = "long", facets = c("Task", "Criterion"), criterion = "Criterion", score = "Score"))
  longData <- .ratingScaleInput(w, wide, integerScores = FALSE)$data
  unidentified <- longData[c(1, 1), , drop = FALSE]
  unidentified$Person <- NA_character_
  unidentified$Performance <- NA_character_
  longData <- rbind(longData, unidentified)
  for (o in list(wide, long)) {
    isWide <- o$layout == "wide"
    data <- if (isWide) w else longData
    input <- .ratingScaleInput(data, o, integerScores = FALSE)
    b <- .gStudyFit(.gStudyScores(input, isWide), o)
    script <- .gStudyScript(b$weights, o)
    result <- runPrintedScript(script, data)
    expect_equal(b$unassigned, if (isWide) 0L else 2L)
    expect_equal(b$used, nrow(w) - 1L)
    expect_equal(b$omitted, 1L)
    expect_equal(nrow(result$complete), b$used)
    expect_equal(result$g$variance_components, b$fit$variance_components, tolerance = 1e-7)
    projection <- mfrmr::mfrm_d_study(b$fit, data.frame(Rater = c(1L, 2L), Task = c(2L, 1L)))
    expect_equal(result$d[names(projection)], projection, tolerance = 1e-7)
    expect_identical(result$d$Plan, c("A", "B"))
  }
})

test_that("both scoring layouts reproduce shared work after trimming performance IDs", {
  for (layout in c("wide", "long")) {
    data <- read.csv(rubricExample(paste0("rubric-", layout, ".csv")))
    shared <- data$EssayID == "E03" & data$Rater == "R01"
    data$EssayID[shared] <- " E03 "
    o <- list(layout = layout, person = "Person", rater = "Rater", responseId = "EssayID",
      facets = if (layout == "wide") "Task" else c("Task", "Criterion"),
      criteria = c("Content", "Organization", "Language"), score = "Score",
      compareRaters = TRUE, panelA = "R01", panelB = c("R02", "R03"))
    fit <- .ratingScaleFit(data, o)$fit
    printed <- suppressWarnings(runPrintedScript(.ratingModelScript(fit, o), data))
    expect_equal(summary(printed$contrast)$SharedResponses, 2L)
    expect_equal(summary(printed$contrast)$Estimate,
      .ratingPanelContrast(fit, "Rater", "EssayID", o$panelA, o$panelB)$Estimate)
  }
  o$panelA <- "unknown\nsecond line"
  invalid <- .ratingModelScript(fit, o)
  expect_true(any(startsWith(invalid, "# Panel comparison unavailable: No calibrated rating for:")))
  expect_silent(parse(text = invalid))
  expect_false(any(grepl("contrast <-", invalid, fixed = TRUE)))
})

test_that("one globally unique work ID serves both roles even with a stale assignment", {
  d <- read.csv(rubricExample("rubric-wide.csv"))
  o <- list(layout = "wide", person = "EssayID", rater = "Rater", responseId = "Person",
    personIsPerformance = TRUE, facets = "Task", criteria = c("Content", "Organization", "Language"),
    compareRaters = TRUE, panelA = "R01", panelB = c("R02", "R03"))
  input <- .ratingScaleInput(d, o)
  expect_identical(input$response, input$person)
  audit <- .ratingScaleAudit(input)
  expect_equal(audit$summary$performances, 12L)
  expect_equal(sum(audit$columns == "EssayID"), 1L)
  fit <- .ratingScaleFit(d, o)$fit
  script <- suppressWarnings(runPrintedScript(.ratingModelScript(fit, o), d))
  expect_equal(summary(script$contrast)$SharedResponses, 2L)
  o$personIsPerformance <- FALSE
  expect_equal(.ratingScaleInput(d, o)$response, "Person")
  o$responseId <- o$person
  expect_error(.ratingScaleInput(d, o), "different data column")
})

test_that("positional calls still select the R script after the panel links option", {
  args <- names(formals(ratingScale))
  expect_identical(args[match("showPanelLinks", args) + 1L], "showRScript")
})
