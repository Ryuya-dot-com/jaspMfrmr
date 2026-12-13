test_that("facet anchors fix only the requested locations across supported calibrations", {
  d <- mfrmr::load_mfrmr_data("example_core")
  o <- list(person = "Person", facets = c("Rater", "Criterion"), score = "Score", modelCriterion = "Criterion",
            useAnchors = TRUE, anchorCells = "Facet\tLevel\tAnchor\nRater\tR01\t0.25\nCriterion\tContent\t-0.4")
  a <- data.frame(Facet = c("Rater", "Criterion"), Level = c("R01", "Content"), Anchor = c(.25, -.4))
  for (model in c("RSM", "PCM", "GMFRM")) {
    for (method in if (model == "GMFRM") "MML" else c("MML", "JML")) {
      o$measurementModel <- model
      o$estimationMethod <- method
      fit <- .ratingScaleFit(d, o)$fit
      ref <- mfrmr::fit_mfrm(d, "Person", c("Rater", "Criterion"), "Score", model = model, method = method,
        step_facet = if (model == "PCM") "Criterion", slope_facet = if (model == "GMFRM") "Criterion", anchors = a)
      expect_true(fit$readiness$ready)
      for (i in seq_len(nrow(a))) {
        rows <- fit$facets$Facet == a$Facet[i] & fit$facets$Level == a$Level[i]
        expect_equal(fit$facets$Estimate[rows], a$Anchor[i], tolerance = 1e-10)
      }
      expect_equal(fit$facets, ref$facets)
      expect_equal(fit$steps, ref$steps)
      if (model == "GMFRM") {
        expect_equal(fit$slopes, ref$slopes)
        lines <- .ratingModelScript(fit, o)
        env <- new.env(parent = globalenv())
        env$sheet <- d
        eval(parse(text = lines[seq(match("as_score <- function(x) {", lines), match("print(fit$readiness)", lines) - 1L)]), env)
        expect_equal(env$fit$facets, ref$facets)
        expect_equal(env$fit$slopes, ref$slopes)
      }
    }
  }
})

test_that("invalid anchors are rejected and deactivating anchoring restores the free fit", {
  d <- mfrmr::load_mfrmr_data("example_core")
  o <- list(person = "Person", facets = c("Rater", "Criterion"), score = "Score", useAnchors = TRUE)
  pairs <- c("Person\tP001\t0" = "Select ordinary JML", "Typo\tR01\t0" = "model facet",
             "Rater\tR01\tInf" = "finite location", "Rater\tR01\t0\nRater\tR01\t1" = "only once",
             "Rater\tunknown\t0" = "No retained rating")
  for (i in seq_along(pairs)) {
    o$anchorCells <- paste("Facet\tLevel\tAnchor", names(pairs)[i], sep = "\n")
    expect_error(.ratingScaleFit(d, o), pairs[i], class = "validationError")
  }
  o$anchorCells <- "Rater\tR01\t0"
  expect_error(.ratingScaleFit(d, o), "headers", class = "validationError")
  o$useAnchors <- FALSE
  expect_null(.ratingScaleFit(d, o)$fit$encoding$anchor_application$individual)
})

test_that("shared-work rosters identify persons and performances across panels", {
  d <- utils::read.csv(rubricExample("rubric-wide.csv"))
  o <- list(layout = "wide", person = "Person", rater = "Rater", responseId = "EssayID",
    facets = "Task", criteria = c("Content", "Organization", "Language"), panelA = "R01", panelB = c("R02", "R03"))
  check <- function(data, options = o) .ratingPanelLinks(.ratingScaleInput(data, options), options)
  full <- check(d)
  expect_equal(full$rows$work, c("E03", "E07"))
  expect_equal(full$rows$B, c("R02", "R03"))
  expect_false(full$missingID)
  long <- .ratingScaleInput(d, o)$data
  opts <- utils::modifyList(o, list(layout = "long", facets = c("Task", "Criterion"), score = "Score"))
  expect_equal(check(long, opts), full)
  d$EssayID[d$Person == "P01"] <- NA_character_
  expect_true(check(d)$missingID)
  d$EssayID[] <- NA_character_
  expect_equal(nrow(check(d)$rows), 0L)
  # Identical labels in different persons are distinct performances.
  z <- d[1:2, ]
  z$Person <- c("P1", "P2")
  z$EssayID <- "draft"
  o$panelB <- "R02"
  expect_equal(nrow(check(z)$rows), 0L)
  z$Person <- "P1"
  expect_equal(nrow(check(z)$rows), 1L)
})

test_that("a script ID fixes its ability under RSM and PCM and preserves extreme ratings", {
  d <- mfrmr::load_mfrmr_data("example_core")
  names(d)[names(d) == "Person"] <- "Script"
  d$Score[d$Script %in% c("P001", "P003")] <- min(d$Score)
  opts <- list(person = "Script", rater = "Rater", facets = "Criterion", score = "Score",
    modelCriterion = "Criterion", estimationMethod = "JML", useAnchors = TRUE,
    anchorCells = "Facet\tLevel\tAnchor\nScript\tP001\t-1\nPerson\tP002\t1\nRater\tR01\t0.1",
    compareRaters = TRUE, panelA = "R01", panelB = "R02", benchmarkSensitivity = TRUE)
  for (model in c("RSM", "PCM")) {
    opts$measurementModel <- model
    fit <- .ratingScaleFit(d, opts)$fit
    persons <- as.data.frame(fit, component = "person")
    fixed <- persons[match(c("P001", "P002"), persons$Person), ]
    expect_equal(fixed$Estimate, c(-1, 1))
    expect_true(all(is.na(fixed$ModelSE)))
    expect_equal(fixed$ObsCount[1], sum(d$Script == "P001"))
    expect_equal(persons$ObsCount[persons$Person == "P003"], 0)
    map <- .ratingScalePlot(fit, "wright")
    bars <- Filter(function(layer) inherits(layer$geom, "GeomRect"), map$layers)[[1L]]
    diamonds <- utils::tail(ggplot2::ggplot_build(map)$data, 1L)[[1L]]
    expect_equal(sum(bars$data$Count), sum(is.finite(persons$Estimate)))
    expect_setequal(diamonds$y, fixed$Estimate)
    expect_true(all(diamonds$shape == 23L))
    expect_match(map$labels$caption, "fixed abilities in the histogram: 2")
    expect_match(map$labels$caption, "not finite: 1")
    sensitivity <- mfrmr::mfrm_anchor_sensitivity(fit, list(AminusB = c(R01 = 1, R02 = -1)))
    expect_equal(sensitivity$RemainingAnchors, c(2L, 1L, 1L))
    panel <- .ratingPanelContrast(fit, "Rater", NULL, opts$panelA, opts$panelB)
    expect_equal(panel$Estimate, sensitivity$Estimate[1])
    # With only the other benchmark fixed, the direct calibration reproduces the release row.
    optsOne <- opts
    optsOne$anchorCells <- sub("Script\tP001\t-1\n", "", opts$anchorCells, fixed = TRUE)
    direct <- .ratingPanelContrast(.ratingScaleFit(d, optsOne)$fit, "Rater", NULL, "R01", "R02")
    expect_equal(sensitivity$Estimate[2], direct$Estimate, tolerance = 1e-6)
    expect_equal(sensitivity$SE[2], direct$SE, tolerance = 1e-6)
    script <- .ratingModelScript(fit, opts)
    env <- new.env(parent = globalenv())
    env$sheet <- d
    invisible(capture.output(eval(parse(text = script[seq(match("as_score <- function(x) {",
      script), length(script))]), env)))
    expect_equal(summary(env$contrast)$Estimate, panel$Estimate)
  }
  opts$anchorCells <- "Facet\tLevel\tAnchor\nScript\tP001\t0\nPerson\tP001\t1"
  expect_error(.ratingScaleFit(d, opts), "only once", class = "validationError")
  opts$anchorCells <- "Facet\tLevel\tAnchor\nScript\tmissing\t0"
  expect_error(.ratingScaleFit(d, opts), "No retained rating", class = "validationError")
  opts$anchorCells <- "Facet\tLevel\tAnchor\nPerson\tR01\t0.1\nScript\tP001\t-1"
  anchors <- .ratingFixedAnchors(opts, list(person = "Script", facets = c("Person", "Criterion")))
  expect_equal(anchors$Facet, c("Person", "Script"))
})

test_that("the JASP person table keeps a fixed extreme and withholds the free extreme", {
  d <- read.csv(test_path("fixtures", "facets-jml-ratings.csv"))
  d$Score[d$Person == 1L] <- 1L
  d$Score[d$Person == 2L] <- 5L
  res <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = d, person = ~Person,
    rater = ~Rater, facets = ~Criterion, score = ~Score, estimationMethod = "JML",
    useAnchors = TRUE, anchorCells = "Facet\tLevel\tAnchor\nPerson\t1\t-0.75\nPerson\t3\t0.25"),
    quiet = TRUE, view = FALSE)$results
  rows <- res$personDetails$collection$personDetails_personMeasures$data
  row <- function(id) Filter(function(x) identical(x$Person, id), rows)[[1L]]
  expect_equal(row("1")$Estimate, -.75)
  expect_equal(row("1")$LocationSource, "Fixed")
  expect_false(is.numeric(row("1")$ModelSE))
  expect_equal(row("2")$LocationSource, "Unavailable")
  expect_false(is.numeric(row("2")$Estimate))
  expect_true(any(grepl("752 of 768", vapply(res$overview$footnotes, "[[", "", "text"))))
})
