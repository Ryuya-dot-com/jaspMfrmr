library(testthat)

if (file.exists("DESCRIPTION") && dir.exists("tests/testthat")) {
  # The JASP workflow sources this file from the module checkout.
  test_local(".")
} else {
  library(jaspMfrmr)
  test_check("jaspMfrmr")
}
