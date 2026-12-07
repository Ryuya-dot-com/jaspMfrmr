test_that("ordinal ratings use their scores, including a nonzero minimum", {
  d <- mfrmr::load_mfrmr_data("example_core")
  baseline <- mfrmr::fit_mfrm(d, "Person", c("Rater", "Criterion"), "Score")
  d$Score <- factor(d$Score, levels = 4:1, ordered = TRUE)
  d <- rbind(d, d[1L, ])
  d$Score[nrow(d)] <- NA
  keys <- c("Person", "Rater", "Criterion", "Score")
  names(d)[match(keys, names(d))] <- paste0("encoded", seq_along(keys))
  options <- list(person = "encoded1", facets = c("encoded2", "encoded3"), score = "encoded4")
  result <- .ratingScaleFit(d, options, function(x) keys[match(x, paste0("encoded", seq_along(keys)))])
  expect_true(result$fit$readiness$ready)
  expect_equal(result$fit$n_obs, 768)
  expect_equal(result$fit$facets, baseline$facets, tolerance = 1e-6)
  expect_match(paste(result$warnings, collapse = " "), "Omitted 1")
})

test_that("invalid ratings and duplicate roles give a validation message", {
  d <- mfrmr::load_mfrmr_data("example_core")
  o <- list(person = "Person", facets = c("Rater", "Criterion"), score = "Score")
  d$Score <- factor(ifelse(d$Score == 1, "low", as.character(d$Score)))
  expect_error(.ratingScaleFit(d, o), "integer scores", class = "validationError")
  o$facets <- "Person"
  expect_error(.ratingScaleFit(d, o), "different data column", class = "validationError")
})

test_that("calibration retains the reason to withhold disconnected measures", {
  d <- mfrmr::load_mfrmr_data("example_core")
  d <- d[d$Criterion == d$Criterion[1L], ]
  group <- as.integer(factor(d$Person)) %% 2L
  d$Rater <- paste(d$Rater, group)
  result <- .ratingScaleFit(d, list(person = "Person", facets = "Rater", score = "Score"))
  expect_false(result$fit$readiness$ready)
  expect_equal(result$fit$connectivity$n_subsets, 2)
  expect_true("disconnected_design" %in% result$fit$readiness$reason_codes)
  tab <- result$fit$facets
  contrast <- .ratingPanelContrast(result$fit, "Rater", NULL,
    tab$Level[1L], tab$Level[which(tab$Subset != tab$Subset[1L])[1L]])
  expect_equal(contrast$Status, "cross_subset_link_unverified")
  expect_true(all(is.na(contrast[c("Estimate", "SE", "Lower", "Upper")])))
  expect_equal(contrast$SharedPersons, 0L)
})
