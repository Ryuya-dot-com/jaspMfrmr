jmlCalibration <- function(ratings, ...) {
  jaspTools::runAnalysisSyntax(jaspMfrmr::ratingScale(data = ratings,
    estimationMethod = "JML", person = ~Person, rater = ~Rater, facets = ~Criterion,
    score = ~Score, ...), quiet = TRUE, view = FALSE)$results
}

test_that("ordinary JML reproduces the FACETS Table 7 measures on the same ratings", {
  # FACETS 4.5.3, scale 1-5, person positive and noncentered, both facets centered,
  # no fixed anchors. Table 7 reports measures/SE to 4 and means/fit to 2 decimals.
  ratings <- read.csv(test_path("fixtures", "facets-jml-ratings.csv"))
  ref <- read.csv(test_path("fixtures", "facets-table7.csv"), colClasses = c(Level = "character"))
  x <- jmlCalibration(ratings)
  expect_null(x$error)
  expect_equal(x$overview$data[[1]]$ratings, 768)
  people <- x$personDetails$collection$personDetails_personMeasures$data
  byLevel <- function(row) paste(row$Facet, row$Level)
  personKeys <- vapply(people, function(row) paste("Person", row$Person), "")
  names(people) <- personKeys
  facets <- x$modelDetails$collection$modelDetails_facetMeasures$data
  names(facets) <- vapply(facets, byLevel, "")
  rows <- c(people, facets)
  keys <- paste(ref$Facet, ref$Level)
  expect_setequal(keys, names(rows))
  thresholds <- c(ObsCount = 0, ObsAvg = .0051, Estimate = .0001, ModelSE = .0001,
                  InfitMnSq = .0051, OutfitMnSq = .0051, FairM = .0051)
  for (stat in names(thresholds)) {
    actual <- vapply(rows[keys], "[[", numeric(1), stat)
    expect_lte(max(abs(actual - ref[[stat]])), unname(thresholds[[stat]]),
               label = stat)
  }
})

test_that("extreme persons count in the scoring sheet and have no finite JML measure", {
  ratings <- read.csv(test_path("fixtures", "facets-jml-ratings.csv"))
  ratings$Score[ratings$Person == 1L] <- 1L
  ratings$Score[ratings$Person == 2L] <- 5L
  x <- jmlCalibration(ratings, categoryUse = TRUE, wrightMap = TRUE)
  expect_null(x$error)
  expect_equal(x$scoringSheet$data[[1]]$used, 768)
  expect_equal(x$overview$data[[1]]$readiness, "Ready")
  expect_equal(x$overview$data[[1]]$zero, 1)
  expect_equal(x$overview$data[[1]]$perfect, 1)
  expect_true(any(grepl("736 of 768", vapply(x$overview$footnotes, "[[", "", "text"))))
  people <- x$personDetails$collection$personDetails_personMeasures$data
  extreme <- Filter(function(row) row$Person %in% c("1", "2"), people)
  expect_length(extreme, 2L)
  expect_equal(vapply(extreme, "[[", numeric(1), "ObsCount"), c(16, 16))
  expect_equal(sort(vapply(extreme, "[[", numeric(1), "ObsAvg")), c(1, 5))
  expect_equal(sum(vapply(Filter(function(row) row$Facet == "Rater", x$modelDetails$collection$modelDetails_facetMeasures$data),
                          "[[", numeric(1), "ObsCount")), 736)
  expect_true(all(vapply(extreme, function(row) identical(row$Estimate, "") &&
    identical(row$ModelSE, ""), logical(1))))
  expect_true(is.numeric(Filter(function(row) row$Person == "3", people)[[1L]]$Estimate))
  counts <- Filter(function(row) row$facet == "Rater", x$categoryUse$data)
  expect_equal(sum(vapply(counts, "[[", numeric(1), "count")), 768)
  expect_false(is.null(x$wrightMap))
  expect_false(isTRUE(x$wrightMap$error))
})

test_that("shared persons cannot separate panel severity from disjoint criterion sets", {
  d <- read.csv(test_path("fixtures", "facets-jml-ratings.csv"))
  d <- d[(d$Rater <= 2) == (d$Criterion <= 2), ]
  x <- jmlCalibration(d, compareRaters = TRUE, panelA = list("1", "2"),
                     panelB = list("3", "4"), raterForest = FALSE)
  expect_null(x$error)
  row <- x$panelContrast$data[[1L]]
  expect_equal(row$SharedPersons, 48)
  expect_equal(row$Status, "The assignments do not identify this contrast")
  expect_equal(unname(unlist(row[c("Estimate", "SE", "Lower", "Upper")])), rep("", 4))
  expect_null(row$NonuniqueValue)
})
