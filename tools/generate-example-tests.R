# Run from the checkout with the module installed and jaspTools configured.
# Keep the generated copies and full expected tables outside the source tree.
destination <- file.path(tempfile("example-tests-", tmpdir = dirname(tempdir())), "jaspMfrmr")
dir.create(destination, recursive = TRUE)
stopifnot(all(file.copy(c("DESCRIPTION", "NAMESPACE", "R", "inst"), destination, recursive = TRUE)))
jaspTools::setPkgOption("reinstall.modules", FALSE)
generated <- jaspTools::makeTestsFromExamples(path = normalizePath("inst/examples"), module.dir = destination)
stopifnot(length(generated) == length(list.files("inst/examples", pattern = "[.]jasp$")))
cat("Generated tests in", destination, "\n")
