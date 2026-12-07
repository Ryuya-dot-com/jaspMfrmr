rubricExample <- function(name) system.file("examples", name, package = "jaspMfrmr")

savedRubricAnalysis <- function(name) {
  con <- unz(rubricExample(name), "analyses.json", open = "r")
  on.exit(close(con))
  jsonlite::fromJSON(paste(readLines(con, warn = FALSE), collapse = "\n"),
                     simplifyVector = FALSE)$analyses[[1L]]
}

test_that("Desktop PCA shows first contrasts and withholds only unsupported groups", {
  d <- read.csv(rubricExample("rubric-long.csv"))
  f <- suppressWarnings(mfrmr::fit_mfrm(d, "Person", c("Rater","Task","Criterion"), "Score", method = "MML"))
  diagnostic <- mfrmr::diagnose_mfrm(f, residual_pca = "both", pca_max_factors = 1L)
  a <- savedRubricAnalysis("rubric-residual-pca.jasp")
  expect_equal(a$options$pcaGrouping, "both")
  rows <- a$results$pcaSummary$data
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
      expect_equal(row$status, ref$error)
      expect_null(a$results[[key]])
    }
  }
  expect_equal(rows[[4L]]$status, diagnostic$residual_pca_overall$error)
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
  vc <- rows("components")
  for (col in names(vc)) expect_equal(vc[[col]], g$variance_components[[col]], tolerance = 1e-6)
  fields <- a$results$plans$schema$fields
  rater <- Filter(function(x) identical(x$name, "Rater"), fields)
  expect_equal(rater[[1L]]$title, "Total raters")
  ds <- rows("plans")
  ref <- mfrmr::mfrm_d_study(g, grid)
  for (col in intersect(names(ds),names(ref))) expect_equal(ds[[col]], ref[[col]], tolerance = 1e-6)
  expect_equal(ds$Ratings, rep(6,2))
  for (key in c("varianceFigure","planFigure")) expect_equal(a$results[[key]]$status,"complete")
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

test_that("unidentified and zero-variance plans retain the reason for withholding results", {
  o <- list(layout = "wide", person = "Person", rater = "Rater", facets = "Task", criteria = c("Content","Organization","Language"))
  prepare <- function(d) .gStudyScores(.ratingScaleInput(d, o, integerScores = FALSE), TRUE)
  sparse <- read.csv(rubricExample("rubric-wide.csv"))
  expect_match(.gStudyFit(prepare(sparse), o)$fit, "not identifiable")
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
  savedRows <- function(key) do.call(rbind, lapply(a$results[[key]]$data, as.data.frame))
  expect_equal(savedRows("scoringSheet")[names(audit$summary)], audit$summary)
  expect_equal(savedRows("raterOverlap")[names(audit$overlap)], audit$overlap)
  expect_setequal(savedRows("sharedPerformances")$performance, audit$coRated$performance)
  expect_equal(savedRows("ratingIssues")$source, which(is.na(d$Fluency)))
  preview <- savedRows("inputPreview")
  expect_equal(preview$field6[preview$field2 == "REC01" & preview$field5 == "Fluency"], 0)
})
