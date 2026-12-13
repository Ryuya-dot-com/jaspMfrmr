test_that("the criterion models calibrate the same ratings from long and wide sheets", {
  d <- mfrmr::load_mfrmr_data("example_core")
  d <- d[c("Person", "Rater", "Criterion", "Score")]
  wide <- reshape(d, idvar = c("Person", "Rater"), timevar = "Criterion", direction = "wide")
  names(wide) <- sub("^Score[.]", "", names(wide))
  # This existing ID forces the generated criterion facet to take a unique name.
  names(wide)[2L] <- "Criterion"
  opts <- list(person = "Person", rater = "Rater", facets = "Criterion", score = "Score",
    modelCriterion = "Criterion", specifyRange = TRUE, ratingMin = 1L, ratingMax = 4L)
  wideOpts <- list(layout = "wide", person = "Person", rater = "Criterion", criteria = names(wide)[-(1:2)],
    specifyRange = TRUE, ratingMin = 1L, ratingMax = 4L)
  for (model in c("PCM", "GMFRM")) {
    for (method in if (model == "PCM") c("MML", "JML") else "MML") {
      opts$measurementModel <- wideOpts$measurementModel <- model
      opts$estimationMethod <- wideOpts$estimationMethod <- method
      a <- .ratingScaleFit(d, opts)$fit
      b <- .ratingScaleFit(wide, wideOpts)$fit
      reference <- mfrmr::fit_mfrm(d, "Person", c("Rater", "Criterion"), "Score", model = model,
        method = method, step_facet = "Criterion", slope_facet = if (model == "GMFRM") "Criterion",
        rating_min = 1L, rating_max = 4L)
      expect_true(a$readiness$ready && b$readiness$ready)
      expect_identical(b$encoding$step_facet, "Criterion.1")
      fields <- c("ScaleLevel", "FromCategory", "ToCategory", "Estimate", "ModelSE")
      expect_equal(a$steps[fields], reference$steps[fields], tolerance = 1e-7)
      expect_equal(b$steps[fields], reference$steps[fields], tolerance = 1e-5)
      if (model == "GMFRM") {
        cols <- c("Level", "Estimate", "ModelSE")
        expect_equal(a$slopes[cols], reference$slopes[cols], tolerance = 1e-7)
        expect_equal(b$slopes[cols], reference$slopes[cols], tolerance = 1e-5)
      }
      curves <- .ratingScalePlot(a, "category_curves", focus = "Content")
      expect_identical(unique(curves$data$ScaleGroup), "Content")
      panels <- ggplot2::ggplot_build(curves)$layout$layout
      expect_equal(as.character(panels$ScaleGroup), "Content")
      # With other facet locations set to zero, adjacent log odds are a * (theta - step).
      probabilities <- curves$data
      bold <- tail(curves$layers, 1L)[[1L]]$data
      maxima <- tapply(probabilities$Probability, probabilities$ThetaIdx, max)
      expect_identical(bold$ScaleGroup, probabilities$ScaleGroup)
      expect_equal(is.finite(bold$Probability),
                   probabilities$Probability == unname(as.numeric(maxima[as.character(probabilities$ThetaIdx)])))
      atZero <- probabilities[probabilities$LinearMeasure == 0, ]
      thresholds <- a$steps$Estimate[a$steps$ScaleLevel == "Content"]
      slope <- if (model == "GMFRM") a$slopes$Estimate[a$slopes$Level == "Content"] else 1
      expect_equal(diff(log(atZero$Probability)), -slope * thresholds, tolerance = 1e-8)
      expect_equal(as.numeric(tapply(probabilities$Probability, probabilities$ThetaIdx, sum)),
                   rep(1, length(unique(probabilities$ThetaIdx))))
      map <- .ratingScalePlot(a, "wright")
      labels <- unlist(lapply(map$layers, function(layer) {
        if (is.data.frame(layer$data)) layer$data$Label
      }))
      expect_true("Content 1 to 2" %in% labels)
      expect_false(any(grepl("NA to NA", labels)))
    }
  }
})

test_that("long criterion roles and the supported estimator are checked before fitting", {
  dat <- mfrmr::load_mfrmr_data("example_core")
  opts <- list(person = "Person", rater = "Rater", facets = "Criterion", score = "Score", measurementModel = "PCM")
  expect_error(.ratingScaleFit(dat, opts), "select it for the model", class = "validationError")
  opts$modelCriterion <- "Rater"
  expect_error(.ratingScaleFit(dat, opts), "select it for the model", class = "validationError")
  opts$modelCriterion <- "Criterion"
  opts$measurementModel <- "GMFRM"
  opts$estimationMethod <- "JML"
  expect_error(.ratingScaleFit(dat, opts), "Select marginal", class = "validationError")
})

test_that("a criterion ID named Common still has its own thresholds for every level", {
  dat <- mfrmr::load_mfrmr_data("example_core")
  names(dat)[names(dat) == "Criterion"] <- "Common"
  opts <- list(person = "Person", facets = c("Common", "Rater"), score = "Score",
    modelCriterion = "Common", measurementModel = "GMFRM")
  fit <- .ratingScaleFit(dat, opts)$fit
  expect_identical(fit$encoding$step_facet, "Common")
  expect_setequal(fit$steps$ScaleLevel, unique(as.character(dat$Common)))
  expect_equal(nrow(fit$steps), 12L)
  expect_true(fit$readiness$ready)
  localMessageLanguage("ja")
  axis <- .ratingScalePlot(fit, "wright")$scales$get_scales("x")
  expect_true("調整後平均評点\n（全評定の\n観点比率）" %in% axis$labels)
})
