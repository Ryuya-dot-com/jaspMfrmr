test_that("the module uses the registered R-universe build of mfrmr", {
  remotes <- utils::packageDescription("jaspMfrmr", fields = "Remotes")
  refs <- trimws(strsplit(remotes, ",", fixed = TRUE)[[1L]])
  ref <- grep("^mfrmr=url::", refs, value = TRUE)
  expect_length(ref, 1L)
  url <- sub("^mfrmr=url::", "", ref)
  expect_identical(url, "https://ryuya-dot-com.r-universe.dev/src/contrib/sha256-2dc3b49d7c0ad117e0a933e6d0e2a27253059378d344bd89011a5bcb71d88e04")
  expect_identical(.scriptStart()[[1L]], sprintf('# pak::pkg_install("%s")', ref))

  expect_true("mfrm_anchor_sensitivity" %in% getNamespaceExports("mfrmr"))
  engine <- utils::packageDescription("mfrmr")
  expect_identical(engine$Version, "0.4.3")
  expect_identical(engine$Repository, "https://ryuya-dot-com.r-universe.dev")
  # renv records the URL, pak records the full ref, and R CMD INSTALL keeps
  # the upstream commit recorded by R-universe in the original tarball.
  if (identical(engine$RemoteType, "url")) {
    expect_true(identical(engine$RemoteUrl, url) || identical(engine$RemotePkgRef, ref))
  } else {
    expect_identical(engine$RemoteSha, "7104f719592d115bc33f86a2175515802ad75ee1")
  }
})
