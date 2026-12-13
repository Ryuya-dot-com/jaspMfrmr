workExample <- function(wide = TRUE, data = NULL, ...) {
  if (is.null(data))
    data <- read.csv(rubricExample(if (wide) "rubric-wide.csv" else "rubric-long.csv"))
  opts <- list(person = "Person", responseId = "EssayID", rater = "Rater", facets = "Task",
    specifyRange = TRUE, ratingMin = 0L, ratingMax = 3L, ...)
  if (wide) {
    opts$layout <- "wide"
    opts$criteria <- c("Content", "Organization", "Language")
  } else {
    opts$layout <- "long"
    opts$score <- "Score"
    opts$facets <- c("Task", "Criterion")
  }
  input <- .ratingScaleInput(data, opts)
  .ratingMatchedData(input, .ratingObservedRatings(input, opts), opts)
}

test_that("matches follow the same work and criterion in either scoring layout", {
  a <- workExample()
  b <- workExample(FALSE)
  expect_equal(length(a$labels), 9L)
  expect_equal(a$score, b$score)
  expect_equal(a$rater, b$rater)
  expect_equal(a$unit, b$unit)
  expect_equal(a$labels, b$labels)
  expect_equal(sum(vapply(split(a$score, a$unit), function(x) length(unique(x)) == 1L, logical(1))), 1L)
  expect_equal(nrow(workExample(workDifferences = TRUE)$details), 16L)
  w <- workExample(workResponse = "E07")
  expect_equal(w$score, c(2, 3, 2, 2, 1, 2))
  expect_equal(w$details$source, rep(c(9L, 8L), 3L))
  expect_equal(w$rater, rep(c("R01", "R03"), 3L))
  expect_equal(workExample(workPerson = "P04")$score, w$score)
  expect_length(workExample(workResponse = "E07", workDifferences = TRUE)$labels, 2L)
  expect_match(workExample(workPerson = "P02", workResponse = "E07"), "No matching")
  one <- workExample(workResponse = "E07", workWideCriterion = "Content")
  long <- workExample(FALSE, workResponse = "E07", workFacet = "Criterion", workLevel = "Content")
  expect_equal(one$score, c(2, 3))
  expect_equal(one$score, long$score)
  expect_equal(long$details$source, c(25L, 22L))
  expect_match(workExample(workResponse = "E07", workWideCriterion = "Organization",
    workDifferences = TRUE), "Clear")
  expect_match(workExample(workPage = 2), "page")
  expect_equal(sum(is.na(.ratingMatchedPlot(a)$data$Rating)), 9L)
  expect_match(jaspGraphs::convertGgplotToPlotly(.ratingMatchedPlot(a)), "E07")
  same <- workExample(workResponse = "E07", workWideCriterion = "Organization")
  expect_equal(same$score, c(2, 2))
  expect_match(jaspGraphs::convertGgplotToPlotly(.ratingMatchedPlot(same)), "Organization")
})

test_that("incomplete or repeated ratings cannot create false matches", {
  d <- read.csv(rubricExample("rubric-wide.csv"))[8:9, ]
  d$Content[1] <- 0L
  d$Language[2] <- NA_integer_
  x <- workExample(data = d)
  expect_equal(x$score, c(2, 0, 2, 2))
  expect_equal(x$details$source, c(2L, 1L, 2L, 1L))
  expect_match(workExample(data = transform(d, Task = c("A", "B"))), "No matching")
  expect_match(workExample(data = transform(d, Person = c("001", "1"))), "No matching")
  expect_match(workExample(data = transform(d, Person = c("A B", "A"),
    EssayID = c("C", "B C"))), "No matching")
  expect_match(workExample(data = transform(d, EssayID = c("E07", NA))), "missing work IDs")
  expect_match(workExample(data = transform(d, EssayID = c(" ", ""))), "missing work IDs")
  expect_match(workExample(data = rbind(d, d[1, ])), "more than once")
  d$Content[2] <- 1
  three <- rbind(d, transform(d[1, ], Rater = "R02", Language = NA_integer_))
  together <- workExample(data = three)
  expect_length(together$labels, 2L)
  expect_equal(together$unit, rep(1:2, each = 3))
  expect_equal(together$score[1:3], c(1, 0, 0))
  expect_length(workExample(data = three, workDifferences = TRUE)$labels, 1L)
  d$Person <- c("A", "A")
  d$EssayID <- c("1", "2")
  expect_match(workExample(data = d), "No matching")
  expect_equal(workExample(data = d, personIsPerformance = TRUE)$score, c(1, 0, 2, 2))
})

test_that("pages partition original ratings even with reused response IDs", {
  d <- read.csv(rubricExample("rubric-wide.csv"))
  all <- do.call(rbind, lapply(1:4, function(i) transform(d, Person = paste(i, Person))))
  pages <- lapply(1:3, function(i) workExample(data = all, workPage = i))
  expect_equal(vapply(pages, function(p) length(p$labels), integer(1)), rep(12L, 3L))
  rows <- do.call(rbind, lapply(pages, "[[", "details"))
  expect_equal(nrow(rows), 72L)
  expect_equal(unique(rows$number), 1:36)
  expect_equal(rows$field1, all$Person[rows$source])
  expect_equal(rows$field2, all$EssayID[rows$source])
  expect_equal(nrow(workExample(data = all, workResponse = "E07")$details), 24L)
  expect_equal(nrow(workExample(data = all, workResponse = "E07", workPerson = "2 P04")$details), 6L)
})

test_that("the form shows raw scores before calibration and preserves fitted agreement", {
  d <- read.csv(rubricExample("rubric-wide.csv"))
  x <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = d, layout = "wide",
    person = ~Person, rater = ~Rater, responseId = ~EssayID, facets = ~Task,
    criteria = ~Content + Organization + Language, matchedWork = TRUE,
    workResponse = "E07", workWideCriterion = "Content", inspectOnly = TRUE),
    quiet = TRUE, view = FALSE)$results
  expect_null(x$error)
  expect_null(x$overview)
  expect_identical(x$matchedWork$collection$matchedWork_plot$status, "complete")
  expect_equal(vapply(x$matchedWork$collection$matchedWork_ratings$data, "[[", numeric(1), "source"), c(9, 8))
  y <- jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = read.csv(rubricExample("rubric-long.csv")),
    person = ~Person, rater = ~Rater, responseId = ~EssayID, facets = ~Task + Criterion,
    score = ~Score, matchedWork = TRUE, workFacet = "Criterion", workLevel = "Language",
    workPerson = "P04", raterAgreement = TRUE, raterForest = FALSE), quiet = TRUE, view = FALSE)$results
  expect_null(y$error)
  expect_equal(vapply(y$matchedWork$collection$matchedWork_ratings$data, "[[", numeric(1), "field6"), c(1, 2))
  expect_equal(y$agreement$data[[1]]$Pairs, 9)
  expect_equal(y$agreement$data[[1]]$ObservedExact, 1/9)
})
