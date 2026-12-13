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

test_that("Wright map translations keep the original facet names, ratings and positions", {
  d <- utils::read.csv(rubricExample("rubric-long.csv"))
  names(d)[3L] <- "Step offsets"
  d[[3L]][d[[3L]] == "R01"] <- "0 to 1"
  names(d)[4L] <- "Fair average"
  f <- suppressWarnings(mfrmr::fit_mfrm(d, names(d)[1L], names(d)[3:5], names(d)[6L], method = "MML"))
  original <- plot(f, type = "wright")
  en <- .ratingScalePlot(f, "wright")
  expect_identical(en$labels$x, original$labels$x)
  expect_identical(en$scales$get_scales("x")$labels, original$scales$get_scales("x")$labels)
  localMessageLanguage("ja")
  ja <- .ratingScalePlot(f, "wright")
  axis <- ja$scales$get_scales("x")
  expect_identical(axis$breaks, en$scales$get_scales("x")$breaks)
  expect_true(all(c("Step offsets", "Fair average", "ステップの\n相対位置", "調整後\n平均評点") %in% axis$labels))
  expect_identical(ja$labels$y, "ロジット")
  expect_match(ja$labels$subtitle, "上方")
  expect_match(ja$labels$x, "受験者数（N = 6、階級幅")
  a <- ggplot2::ggplot_build(en)$data
  b <- ggplot2::ggplot_build(ja)$data
  i <- which(vapply(b, function(layer) "0 to 1" %in% layer$label, logical(1)))
  expect_length(i, 1L)
  expect_true(all(c("0 to 1", "0 → 1", "1 → 2", "2 → 3") %in% b[[i]]$label))
  expect_identical(a[[i]][c("x", "y")], b[[i]][c("x", "y")])
  wide <- .ratingScalePlot(f, "wright", wide = TRUE)
  expect_true("観点" %in% wide$scales$get_scales("x")$labels)
  expect_true("Criterion" %in% axis$labels)
  curves <- .ratingScalePlot(f, "category_curves")
  expect_identical(curves$labels$y, "カテゴリーの選択確率")
  expect_match(curves$labels$subtitle, "太線")
  key <- curves$guides$guides$colour$params$override.aes
  expect_length(key$shape, nlevels(curves$data$Category))
  expect_length(key$linetype, nlevels(curves$data$Category))
  expect_true(all(vapply(c("colour", "linetype", "shape"), function(aes)
    identical(curves$scales$get_scales(aes)$name, "カテゴリー"), logical(1))))
})

test_that("calibration warnings are translated at display time with their original counts and IDs", {
  omitted <- "Omitted 3 rating row(s). First row: 10. Missing IDs: 2, missing scores: 1, missing weights: 0, zero weights: 0."
  gap <- paste("Missing intermediate score categories. Preserved rubric codes. Observed score (count): 1 (1), 3 (1).",
               "Single ratings next to a gap: 1 at input row 2, 3 at input row 4.")
  expect_identical(.ratingEngineWarning(omitted), omitted)
  expect_identical(.ratingEngineWarning(gap), gap)
  localMessageLanguage("ja")
  expect_match(.ratingEngineWarning(omitted), "除外した評定は 3 件")
  expect_match(.ratingEngineWarning(omitted), "元データの 10 行目.*ID の欠測 2 件、評点の欠測 1 件")
  expect_match(.ratingEngineWarning(gap), "1（評定データの 2 行目）, 3（評定データの 4 行目）", fixed = TRUE)
  expect_match(.ratingEngineWarning("Trimmed whitespace in rating IDs: 評価者, 100% ID."),
               "（評価者, 100% ID）", fixed = TRUE)
  expect_identical(.ratingEngineWarning("Unknown warning: 100%"), "Unknown warning: 100%")
})
