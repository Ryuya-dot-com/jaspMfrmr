test_that("positional arguments retain the 0.1.0 public calling convention", {
  rating <- match.call(ratingScale, quote(ratingScale(d, "1", TRUE, FALSE, TRUE)))
  expect_identical(names(as.list(rating)[-1L]),
                   c("data", "version", "categoryCurves", "commonPlan", "compareRaters"))
  plan <- match.call(generalizability, quote(generalizability(d, "1", ~A+B, NULL, TRUE, "nested")))
  expect_identical(names(as.list(plan)[-1L]),
                   c("data", "version", "criteria", "criterion", "customWeights", "design"))
  for (field in c("biasCriterion", "biasWideLevel", "mapCriterion", "modelCriterion",
                  "shownWideCriterion", "workFacet", "workWideCriterion"))
    expect_identical(formals(ratingScale)[[field]], "", info = field)
  expect_error(ratingScale(unknownOption = TRUE), "unknownOption")
  expect_error(generalizability(unknownOption = TRUE), "unknownOption")
})

test_that("installed help covers both entry points and their documented signatures", {
  pages <- tools::Rd_db("jaspMfrmr")
  for (name in c("ratingScale", "generalizability")) {
    page <- pages[[paste0(name, ".Rd")]]
    tags <- vapply(page, attr, "", "Rd_tag")
    expect_setequal(unlist(page[tags == "\\alias"], use.names = FALSE),
                    c(name, paste0(name, "Internal")))
    usage <- paste(unlist(page[tags == "\\usage"]), collapse = "")
    call <- parse(text = usage, keep.source = FALSE)[[1L]]
    expect_identical(call[[1L]], as.name(name))
    public <- formals(getExportedValue("jaspMfrmr", name))
    expect_identical(names(as.list(call)[-1L]), c(head(names(public), -1L), ""))
    keys <- setdiff(names(public), "...")
    expect_identical(as.list(call)[keys], as.list(public)[keys])
    expect_identical(tail(as.list(call), 1L)[[1L]], quote(...))
  }
})
