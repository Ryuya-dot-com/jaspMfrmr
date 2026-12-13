test_that("Desktop PCA shows first contrasts and withholds only unsupported groups", {
  d <- read.csv(rubricExample("rubric-long.csv"))
  f <- suppressWarnings(mfrmr::fit_mfrm(d, "Person", c("Rater","Task","Criterion"), "Score", method = "MML"))
  diagnostic <- mfrmr::diagnose_mfrm(f, residual_pca = "both", pca_max_factors = 1L)
  a <- savedRubricAnalysis("rubric-residual-pca.jasp")
  expect_equal(a$options$pcaGrouping, "both")
  rows <- a$results$pcaSummary$data
  notes <- vapply(a$results$pcaSummary$footnotes, "[[", "", "text")
  checkWithheld <- function(i, reason) {
    expect_equal(rows[[i]]$status, sprintf("Withheld (%d)", i))
    expect_true(any(grepl(paste0(rows[[i]]$status, ". ", reason), notes, fixed = TRUE)))
  }
  for (i in 1:3) {
    row <- rows[[i]]
    ref <- diagnostic$residual_pca_by_facet[[row$group]]
    counts <- crossprod(is.finite(as.matrix(ref$residual_matrix)))
    expect_equal(c(row$minPersons,row$maxPersons), range(counts[upper.tri(counts)]))
    key <- paste0("pcaPlot",i)
    if (is.null(ref$error)) {
      expect_equal(row$eigenvalue, eigen(ref$cor_matrix, symmetric = TRUE, only.values = TRUE)$values[1L], tolerance = 1e-6)
      expect_match(a$results[[key]]$title, row$group, fixed = TRUE)
    } else {
      checkWithheld(i, ref$error)
      expect_null(a$results[[key]])
    }
  }
  checkWithheld(4L, diagnostic$residual_pca_overall$error)
  expect_null(a$results$pcaPlot4)
})

test_that("Desktop crossed scoring plans retain weights, uncertainty and rating effort", {
  d <- read.csv(rubricExample("rubric-planning.csv"))
  weights <- c(Content = .5, Organization = .3, Language = .2)
  grid <- data.frame(Rater = c(2, 1), Task = c(1, 2))
  g <- mfrmr::mfrm_g_study(d, person = "Person", facets = c("Rater","Task"),
                           scores = names(weights), weights = weights, method = "urgenova")
  a <- savedRubricAnalysis("rubric-planning.jasp")
  rows <- function(key) do.call(rbind, lapply(a$results[[key]]$data, as.data.frame))
  expect_equal(rows("weights")$weight, unname(weights))
  vc <- do.call(rbind, lapply(a$results$gDetails$collection$gDetails_components$data, as.data.frame))
  for (col in names(vc)) expect_equal(vc[[col]], g$variance_components[[col]], tolerance = 1e-6)
  fields <- a$results$plans$schema$fields
  rater <- Filter(function(x) identical(x$name, "Rater"), fields)
  expect_equal(rater[[1L]]$title, "Total raters")
  ds <- rows("plans")
  ref <- mfrmr::mfrm_d_study(g, grid)
  for (col in intersect(names(ds),names(ref))) expect_equal(ds[[col]], ref[[col]], tolerance = 1e-6)
  expect_equal(ds$Ratings, rep(6,2))
  expect_equal(a$results$gDetails$collection$gDetails_varianceFigure$status, "complete")
  expect_equal(a$results$planFigure$status, "complete")
})

test_that("nested and incomplete fixed composites retain their scoring occasions", {
  d <- mfrmr::load_mfrmr_data("example_gtheory_nested")
  d$Organization[1] <- NA_real_
  o <- list(layout = "wide", person = "Person", rater = "Rater", facets = "Task",
            criteria = c("Content","Organization"), design = "nested")
  input <- .ratingScaleInput(d, o, integerScores = FALSE)
  audit <- .ratingScaleAudit(input, raterParent = "Task")
  expect_equal(audit$summary$raters, nrow(unique(d[c("Task","Rater")])))
  expect_equal(nrow(audit$overlap), choose(audit$summary$raters, 2))
  wide <- .gStudyScores(input, TRUE)
  bundle <- .gStudyFit(wide, o)
  expect_s3_class(bundle$fit, "mfrm_gtheory")
  expect_equal(c(bundle$used, bundle$omitted), c(nrow(d)-1L, 1L))
  ref <- mfrmr::mfrm_g_study(d, person = "Person", facets = c("Rater","Task"),
    scores = o$criteria, nesting = c(Rater = "Task"), method = "urgenova", missing = "omit")
  grid <- data.frame(Rater = c(1,2), Task = c(2,1))
  expect_equal(mfrmr::mfrm_d_study(bundle$fit, grid), mfrmr::mfrm_d_study(ref, grid), tolerance = 1e-6)
  within <- list(person = "Person", rater = "Rater", facets = c("Task","Criterion"), score = "Score")
  long <- .ratingScaleInput(input$data, within, integerScores = FALSE)
  paired <- .gStudyScores(long, FALSE)
  expect_equal(paired$data, wide$data)
  dup <- long
  dup$data <- rbind(dup$data,dup$data[1L, ])
  expect_error(.gStudyScores(dup, FALSE), "repeated rows")
  expect_error(.gStudyFit(wide, list(customWeights = TRUE, weightCells = "Criterion\tWeight\nContent\t-1\nOrganization\t2")), "positive")
})

test_that("D-study lines vary the task count at fixed rater counts and mark both plans", {
  d <- read.csv(rubricExample("rubric-planning.csv"))
  g <- mfrmr::mfrm_g_study(d, person = "Person", facets = c("Rater","Task"),
    scores = c("Content", "Organization", "Language"), weights = c(.5, .3, .2), method = "urgenova")
  grid <- data.frame(Rater = c(2L, 1L), Task = c(1L, 2L))
  plans <- mfrmr::mfrm_d_study(g, grid)
  plans$Plan <- c("A", "B")
  plot <- .gStudyPlanPlot(.gStudyProjections(g, plans, list()), plans, FALSE)
  expect_match(plot$labels$subtitle, "Readings per person: 2.*A: 1 x 2.*B: 2 x 1")
  expect_s3_class(plot$layers[[1L]]$geom, "GeomLine")
  expect_equal(plot$scales$get_scales("linetype")$guide, "none")
  expect_equal(plot$guides$guides$colour$params$override.aes$linetype, c("solid", "dashed"))
  expect_setequal(plot$data$Task, 1:3)
  expect_setequal(as.character(plot$data$Rater), c("1", "2"))
  refGrid <- expand.grid(Rater = 1:2, Task = 1:3)
  ref <- mfrmr::mfrm_d_study(g, refGrid)
  expect_equal(plot$data$Coefficient, c(ref$G, ref$Phi))
  marks <- plot$layers[[2L]]$data
  for (i in 1:2) {
    selected <- marks[marks$Plan == plans$Plan[i], , drop = FALSE]
    expect_equal(selected$Task, rep(plans$Task[i], 2))
    expect_setequal(selected$Coefficient, c(plans$G[i], plans$Phi[i]))
  }

  same <- plans[c(1L, 1L), ]
  same$Plan <- c("A", "B")
  expect_null(.gStudyPlanPlot(.gStudyProjections(g, same, list()), same, FALSE)$labels$subtitle)
  expect_equal(.gStudyPlanPlot(.gStudyProjections(g, same, list()), same, FALSE)$layers[[2L]]$data$Plan, c("A/B", "A/B"))
})

test_that("custom D-study ranges project every requested plan and filter A/B markers", {
  d <- read.csv(rubricExample("rubric-planning.csv"))
  g <- mfrmr::mfrm_g_study(d, person = "Person", facets = c("Rater", "Task"),
    scores = c("Content", "Organization", "Language"), weights = c(.5, .3, .2), method = "urgenova")
  o <- list(customProjection = TRUE, taskFrom = 2L, taskTo = 9L, taskBy = 2L,
            raterFrom = 1L, raterTo = 5L, raterBy = 2L)
  plans <- mfrmr::mfrm_d_study(g, data.frame(Rater = c(2L, 1L), Task = c(1L, 2L)))
  plans$Plan <- c("A", "B")
  x <- .gStudyProjections(g, plans, o)
  expected <- expand.grid(Rater = c(1L, 3L, 5L), Task = c(2L, 4L, 6L, 8L))
  expect_equal(x, mfrmr::mfrm_d_study(g, expected))
  p <- .gStudyPlanPlot(x, plans, FALSE)
  expect_setequal(p$layers[[2L]]$data$Plan, "B")
  expect_equal(sort(unique(p$data$Task)), expected$Task[!duplicated(expected$Task)])
  expect_equal(nrow(x), 12L)

  single <- .gStudyProjections(g, plans, utils::modifyList(o, list(taskFrom = 6L, taskTo = 6L, raterTo = 15L)))
  p <- .gStudyPlanPlot(single, plans, FALSE)
  expect_s3_class(p$layers[[1]]$geom, "GeomPoint")
  expect_equal(nrow(p$layers[[2L]]$data), 0L)
  expect_no_warning(ggplot2::ggplot_build(p))
  expect_setequal(ggplot2::layer_data(p, 1L)$x, single$Rater)
  expect_equal(p$labels$x, "Total raters")
  expect_equal(p$labels$subtitle, "Tasks per person: 6")
  marks <- single[c(1, 3), ]
  marks$Plan <- c("A", "B")
  # Equal coefficients at different rater counts occupy different positions.
  marks$G <- .8
  p <- .gStudyPlanPlot(single, marks, TRUE)
  expect_equal(p$labels$x, "Raters per task")
  drawn <- p$layers[[2L]]$data
  expect_setequal(drawn$Plan, c("A", "B"))
  expect_setequal(drawn$Rater, marks$Rater)
  single$G <- NA_real_
  single$GStatus <- "Zero total variance"
  marks$G <- NA_real_
  expect_match(.gStudyPlanPlot(single, marks, TRUE)$labels$caption, "Zero total variance")
  one <- .gStudyProjections(g, plans, utils::modifyList(o, list(taskTo = 2L, raterTo = 1L)))
  expect_equal(nrow(one), 1L)
  expect_no_warning(ggplot2::ggplot_build(.gStudyPlanPlot(one, plans, FALSE)))
  expect_error(.gStudyProjections(g, plans, utils::modifyList(o, list(taskTo = 1L))), "start")
  expect_error(.gStudyProjections(g, plans, utils::modifyList(o, list(raterBy = 0L))), "positive")
  expect_error(.gStudyProjections(g, plans, utils::modifyList(o, list(taskBy = .5))), "whole")
  expect_error(.gStudyProjections(g, plans, utils::modifyList(o, list(taskTo = 2000000000L))), "10,000")
})

test_that("unidentified and zero-variance plans retain the reason for withholding results", {
  o <- list(layout = "wide", person = "Person", rater = "Rater", facets = "Task", criteria = c("Content","Organization","Language"))
  prepare <- function(d) .gStudyScores(.ratingScaleInput(d, o, integerScores = FALSE), TRUE)
  sparse <- read.csv(rubricExample("rubric-wide.csv"))
  withheld <- .gStudyFit(prepare(sparse), o)
  expect_match(withheld$fit, "not identifiable")
  expect_true(withheld$noSharedTasks)
  expect_equal(c(withheld$used, withheld$omitted), c(14L, 1L))
  local_mocked_bindings(createJaspHtml = function(...) list(...))
  results <- new.env(parent = emptyenv())
  results$addCitation <- function(x) invisible(NULL)
  results$gState <- list(object = withheld)
  results$weights <- withheld$weights
  generalizabilityInternal(results, sparse, c(o, list(task = "Task")))
  expect_equal(results$gStudyWarning$elementType, "errorMsg")
  expect_equal(results$gStudyWarning$position, 0)
  expect_match(results$gStudyWarning$text, "No rater scored the same person")
  expect_null(results$planFigure)
  expect_false(.gStudyFit(prepare(sparse), list(design = "nested"))$noSharedTasks)
  zero <- read.csv(rubricExample("rubric-planning.csv"))
  zero[o$criteria] <- 0
  g <- .gStudyFit(prepare(zero),o)$fit
  ds <- mfrmr::mfrm_d_study(g, data.frame(Task = 2L, Rater = 1L))
  expect_true(is.na(ds$G) && is.na(ds$Phi))
  expect_equal(ds$PhiStatus, "Zero total variance")
})

test_that("the speaking trial opens with the same ratings and overlap as its CSV", {
  d <- read.csv(rubricExample("speaking-wide.csv"))
  a <- savedRubricAnalysis("speaking-wide.jasp")
  expect_equal(a$options$responseId$value, "Recording")
  expect_equal(unlist(a$options$criteria$value), names(d)[5:7])
  opts <- list(layout = "wide", person = "Speaker", rater = "Rater", responseId = "Recording",
               facets = "Task", criteria = names(d)[5:7])
  audit <- .ratingScaleAudit(.ratingScaleInput(d, opts))
  savedRows <- function(key) {
    table <- if (key == "scoringSheet") a$results$scoringSheet else
      a$results$inputDetails$collection[[paste0("inputDetails_", key)]]
    do.call(rbind, lapply(table$data, as.data.frame))
  }
  expect_equal(savedRows("scoringSheet")[names(audit$summary)], audit$summary)
  expect_equal(savedRows("raterOverlap")[names(audit$overlap)], audit$overlap)
  expect_setequal(savedRows("sharedPerformances")$performance, audit$coRated$performance)
  expect_equal(savedRows("ratingIssues")$source, which(is.na(d$Fluency)))
  preview <- do.call(rbind, lapply(a$results$inputDetails$collection$inputDetails_inputPreview$data, as.data.frame))
  expect_equal(preview$field6[preview$field2 == "REC01" & preview$field5 == "Fluency"], 0)
})

test_that("long G-studies count unidentified rows and retain all fixed criteria", {
  w <- read.csv(rubricExample("rubric-planning.csv"))
  o <- list(layout = "wide", person = "Person", rater = "Rater", facets = "Task",
            criteria = c("Content", "Organization", "Language"))
  d <- .ratingScaleInput(w, o, integerScores = FALSE)$data
  unassigned <- d[c(1, 1), ]
  unassigned$Person <- NA_character_
  run <- function(data) {
    jaspTools::runAnalysisSyntax(jaspMfrmr::generalizability(data = data, layout = "long",
      person = ~Person, rater = ~Rater, task = ~Task, criterion = ~Criterion, score = ~Score,
      variancePlot = FALSE, planPlot = FALSE), quiet = TRUE, view = FALSE)$results
  }
  x <- run(rbind(d, unassigned))
  expect_null(x$error)
  notes <- vapply(x$weights$footnotes, "[[", "", "text")
  expect_true(any(grepl("Complete scoring occasions: 180.", notes, fixed = TRUE)))
  expect_true(any(grepl("Additionally excluded 2 input rows", notes, fixed = TRUE)))
  expect_length(x$plans$data, 2L)

  unassigned$Criterion <- "Extra"
  incomplete <- run(rbind(d, unassigned))
  expect_length(incomplete$weights$data, 4L)
  expect_null(incomplete$plans)
  expect_true(any(grepl("Complete scoring occasions: 0.", vapply(incomplete$weights$footnotes,
    "[[", "", "text"), fixed = TRUE)))
  empty <- run(unassigned)
  expect_null(empty$plans)
  expect_match(empty$gStudyWarning$text, "No scoring occasion has all model IDs")
})

test_that("the variance legend describes interactions and residuals in replicated designs", {
  w <- read.csv(rubricExample("rubric-planning.csv"))
  g <- mfrmr::mfrm_g_study(rbind(w, w), person = "Person", facets = c("Rater", "Task"),
    scores = c("Content", "Organization", "Language"), method = "urgenova")
  localMessageLanguage("ja")
  p <- .gStudyVariancePlot(g)
  role <- as.character(p$data$Role[match(c("Rater:Task", "Residual"), p$data$Component)])
  for (key in c("colour", "shape", "linetype"))
    expect_equal(unname(p$scales$get_scales(key)$labels[role]),
                 c("絶対評価で加わる誤差", "全域得点または相対評価の誤差"))
  expect_equal(.gStudyComponentLabels("Residual"), "残差")
  guide <- p$guides$guides$colour$params$override.aes
  expect_equal(guide$shape, c(16, 17))
  expect_equal(guide$linetype, c("solid", "dashed"))
  expect_no_warning(ggplot2::ggplot_build(p))
})


test_that("requested plots explain zero variance in both form languages", {
  d <- read.csv(rubricExample("rubric-planning.csv"))
  d[c("Content", "Organization", "Language")] <- 0
  for (lang in c("en", "ja")) {
    localAnalysisLanguage(lang)
    r <- jaspTools::runAnalysisSyntax(jaspMfrmr::generalizability(data = d, person = ~Person,
      rater = ~Rater, task = ~Task, criteria = ~Content + Organization + Language,
      planPlot = TRUE, variancePlot = TRUE), quiet = TRUE, view = FALSE)$results
    expect_null(r$error)
    expect_match(r$planFigure$text, if (lang == "en") "Zero total variance" else "全分散が 0")
    expect_false(r$gDetails$initCollapsed)
    expect_match(r$gDetails$collection$gDetails_varianceFigure$text, if (lang == "en") "total variance is zero" else "全分散がゼロ")
  }
})
