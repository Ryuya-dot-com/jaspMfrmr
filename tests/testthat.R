library(testthat)

if (identical(Sys.info()[["sysname"]], "Linux") && !nzchar(Sys.getenv("DISPLAY")) &&
    !nzchar(Sys.getenv("QT_QPA_PLATFORM")))
  Sys.setenv(QT_QPA_PLATFORM = "offscreen")

if (file.exists("DESCRIPTION") && dir.exists("tests/testthat")) {
  # The wrapper locates the installed qml/ directory. Test the checkout as installed.
  lib <- tempfile("module-library-")
  dir.create(lib)
  utils::install.packages(".", lib = lib, repos = NULL, type = "source")
  stopifnot(dir.exists(file.path(lib, "jaspMfrmr", "qml")))
  .libPaths(c(lib, .libPaths()))
  test_dir("tests/testthat", package = "jaspMfrmr", load_package = "installed")
} else {
  library(jaspMfrmr)
  test_check("jaspMfrmr")
}
