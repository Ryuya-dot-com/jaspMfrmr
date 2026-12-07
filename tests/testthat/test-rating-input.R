rubricFixture <- function(layout) {
  path <- system.file("examples", paste0("rubric-", layout, ".csv"), package = "jaspMfrmr")
  read.csv(path, stringsAsFactors = FALSE)
}

test_that("wide and long rubric sheets retain the same rows, scores and calibration", {
  w <- rubricFixture("wide")
  l <- rubricFixture("long")
  base <- list(person = "Person", responseId = "Performance", rater = "Rater",
               ratingMin = 0L, ratingMax = 3L, specifyRange = TRUE)
  wide <- c(base, list(layout = "wide", facets = "Task", criteria = names(w)[5:7]))
  long <- c(base, list(facets = c("Task", "Criterion"), score = "Score"))
  wi <- .ratingScaleInput(w, wide)
  li <- .ratingScaleInput(l, long)
  expect_equal(wi$data[names(l)], l)
  expect_equal(li$data[names(l)], l)
  audit <- .ratingScaleAudit(wi)
  expect_equal(unname(unlist(audit$summary)), c(15,45,44,1,1,0,0,6,12,3))
  expect_equal(audit$overlap$persons, rep(4L, 3L))
  expect_equal(audit$overlap$performances, rep(1L, 3L))
  expect_setequal(audit$coRated$performance, c("E03","E07","E11"))
  expect_equal(audit$issues$source, 7L)
  expect_equal(audit$preview$source[1:3], rep(1L, 3L))
  expect_equal(sum(wi$data$Score == 0, na.rm = TRUE), 1)
  wf <- suppressWarnings(.ratingScaleFit(w, wide)$fit)
  lf <- suppressWarnings(.ratingScaleFit(l, long)$fit)
  expect_true(wf$readiness$ready)
  for (component in c("person", "facets", "steps"))
    expect_equal(as.data.frame(wf, component = component), as.data.frame(lf, component = component))
})

test_that("rater overlap distinguishes unknown, zero and repeated performances", {
  w <- rubricFixture("wide")
  opt <- list(layout = "wide", person = "Person", rater = "Rater", responseId = "Performance",
              facets = "Task", criteria = names(w)[5:7])
  audit <- function(x, o = opt) .ratingScaleAudit(.ratingScaleInput(x, o))
  x <- w[c(1L, 2L, 1L), ]
  a <- audit(x)
  expect_equal(a$overlap$persons, 1L)
  expect_equal(a$overlap$performances, 0L)
  expect_equal(a$issues$source, rep(c(1L,3L), each = 3L))
  x$Performance[1] <- NA
  a <- audit(x)
  expect_true(is.na(a$overlap$performances))
  expect_true(is.na(a$summary$performances))
  expect_equal(a$summary$used, 9L)
  expect_true(is.na(audit(w, opt[names(opt) != "responseId"])$summary$performances))
  x$Person[2] <- " "
  x$Language[2] <- NA
  s <- audit(x)$summary
  expect_equal(c(s$used, s$omitted, s$missingIDOnly, s$missingBoth), c(6L, 3L, 2L, 1L))
  names(w)[4] <- "Criterion"
  opt$facets <- "Criterion"
  w$Content <- ordered(w$Content, levels = 3:0)
  expect_equal(.ratingScaleInput(w,opt)$facets, c("Rater","Criterion","Criterion.1"))
  w$Organization[7] <- NaN
  scores <- .ratingScaleInput(w,opt)$data$Score
  expect_equal(sum(is.na(scores)), 1L)
  expect_false(any(is.nan(scores)))
  w$Language[1] <- 1.5
  expect_error(.ratingScaleInput(w,opt), "Language.*row 1", class = "validationError")
})
