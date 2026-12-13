rubricExample <- function(name) system.file("examples", name, package = "jaspMfrmr")

savedRubricAnalysis <- function(name) {
  con <- unz(rubricExample(name), "analyses.json", open = "r")
  on.exit(close(con))
  jsonlite::fromJSON(paste(readLines(con, warn = FALSE), collapse = "\n"),
                     simplifyVector = FALSE)$analyses[[1L]]
}

localMessageLanguage <- function(language, .local_envir = parent.frame()) {
  # GNU gettext disables translation in C locales and caches previous lookups.
  withr::local_envvar(LC_ALL = NA, LC_MESSAGES = NA, .local_envir = .local_envir)
  if (.Platform$OS.type == "unix" && Sys.getlocale("LC_MESSAGES") %in% c("C", "POSIX", "C.UTF-8", "C.utf8"))
    withr::local_locale(c(LC_MESSAGES = "en_US.UTF-8"), .local_envir = .local_envir)
  withr::local_language(language, .local_envir = .local_envir)
}

localAnalysisLanguage <- function(language, .local_envir = parent.frame()) {
  # jaspTools selects the form language. R messages also need a fresh gettext lookup.
  localMessageLanguage(language, .local_envir)
  withr::local_envvar(LANG = language, .local_envir = .local_envir)
  jaspTools::setPkgOption("language", language)
  withr::defer(jaspTools::setPkgOption("language", "en"), envir = .local_envir)
}
