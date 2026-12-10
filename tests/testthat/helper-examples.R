rubricExample <- function(name) system.file("examples", name, package = "jaspMfrmr")

savedRubricAnalysis <- function(name) {
  con <- unz(rubricExample(name), "analyses.json", open = "r")
  on.exit(close(con))
  jsonlite::fromJSON(paste(readLines(con, warn = FALSE), collapse = "\n"),
                     simplifyVector = FALSE)$analyses[[1L]]
}
