# Install jaspMfrmr

[Quick start](../README.md) · [日本語版](setup.ja.md) · [Visualization gallery](../gallery/README.md)

## Install jaspMfrmr 0.2.0

For **JASP Desktop 0.99.0 on an Apple Silicon Mac**, download the [Mac module (.JASPModule)](https://github.com/Ryuya-dot-com/jaspMfrmr/releases/download/v0.2.0/jaspMfrmr_0.2.0_MacOS_arm64.JASPModule). On the [release page](https://github.com/Ryuya-dot-com/jaspMfrmr/releases/tag/v0.2.0), choose the file ending in `.JASPModule` under **Assets**. The source ZIP and SHA-256 checksums are also available there.

There is no 0.2.0 installer for Windows, Linux or Intel Macs. Developers can [build from a checkout](#build-from-a-checkout). On Windows x64, the [earlier catalog release](#install-the-earlier-catalog-release-010) is also available.

### Install on a Mac

1. Open **☰ → Preferences → Advanced** in the upper left of JASP and check **Developer mode**. On a Mac, you can also press **Command + comma** to open Preferences.

   <img src="../man/figures/developer-mode.png" width="176" alt="Developer mode checked">

2. Close Preferences and click the blue **+** in the upper right. Choose **Install Local Module** at the top of the right panel and open `jaspMfrmr_0.2.0_MacOS_arm64.JASPModule`.

   <img src="../man/figures/install-local-module.png" width="360" alt="Blue plus sign above the Install Local Module button">

3. Open the [writing example (.jasp)](https://raw.githubusercontent.com/Ryuya-dot-com/jaspMfrmr/v0.2.0/inst/examples/start/rubric-wide.jasp) in JASP. Look for **MFRM & G-theory** in the ribbon. The first table, **Scoring sheet**, should show **44** under **Used ratings**. The essay ID column is `EssayID`.

   <img src="../man/figures/mfrmr-ribbon.png" width="143" alt="MFRM &amp; G-theory in the ribbon after opening the example">

### Troubleshooting and upgrades

- **Install Local Module is missing.** Check **Developer mode** in **Preferences → Advanced**. You can leave **Module library URL** unchanged and skip the catalog search.
- **The ribbon button is dimmed.** Open a data file or the writing example to activate the analysis menu.
- **Upgrading from 0.1.0** follows the same installation steps. Keep the original file and refresh a copy of each older analysis. Before saving, check that the software citation lists mfrmr **0.4.3** and review the scoring columns and settings.

## Install the earlier catalog release (0.1.0)

The [module catalog](https://ryuya-dot-com.github.io/jaspMfrmr/) provides version 0.1.0 for JASP Desktop 0.99.0 on Windows x64 and Apple Silicon Macs.

1. In JASP, open **Preferences → Advanced** and enable **Developer mode**.
2. Set **Module library URL** to `https://ryuya-dot-com.github.io/jaspMfrmr/`.
3. Select **+** in the analysis ribbon and install **Many-Facet Rasch**.
4. Open the [writing example for the catalog release (.jasp)](https://raw.githubusercontent.com/Ryuya-dot-com/jaspMfrmr/v0.1.0/inst/examples/rubric-wide.jasp).

In this example, `Person` identifies the writer and `Performance` identifies the essay.

## Build from a checkout

Use R 4.5.2 for JASP 0.99. The module pins the mfrmr 0.4.3 release from the author’s R-universe. The URL identifies the source archive by SHA-256. [Upstream source](https://github.com/Ryuya-dot-com/mfrmr/commit/7104f719592d115bc33f86a2175515802ad75ee1) · [R-universe package](https://ryuya-dot-com.r-universe.dev/mfrmr)

```r
renv::restore()
pin <- renv::lockfile_read("renv.lock")$Packages$mfrmr
engine <- packageDescription("mfrmr")
stopifnot(identical(engine$Version, pin$Version),
          identical(engine$Repository, pin$Repository),
          identical(engine$RemoteUrl, pin$RemoteUrl),
          "mfrm_anchor_sensitivity" %in% getNamespaceExports("mfrmr"))
```

For the original catalog release use the source and instructions from its tag. [Catalog release 0.1.0](https://github.com/Ryuya-dot-com/jaspMfrmr/releases/tag/v0.1.0)

### Prepare a library on Apple Silicon

To prepare a development library for JASP 0.99 on Apple Silicon, use R 4.5.2, Python 3 and the Xcode Command Line Tools. Run the following in the restored project.

```r
projectLibrary <- renv::paths$library()
install.packages(".", repos = NULL, type = "source", lib = projectLibrary)
destination <- path.expand("~/Library/Application Support/jaspMfrmr/JASP-0.99-0.2.0")
stopifnot(system2("python3", shQuote(c("tools/prepare-jasp-macos.py", projectLibrary, destination))) == 0)
```

### Load the developer module

In **Preferences → Advanced**, enable **Developer mode** and **Enable renv mode**. Set **Project library** to the prepared library and **Module name** to `jaspMfrmr`, then choose **Install Developer Module**. The [48-person example](../inst/examples/start/many-facet-rating-scale.jasp) includes 768 ratings.

### Regenerate the R functions

From the project root, use R with jaspSyntax 1.4.8. Run `Rscript tools/update-wrappers.R` after editing the QML forms. Run `Rscript tools/update-wrappers.R --check` to check without writing files. The script generates each JASP wrapper in a temporary directory and uses the public calls in the [rating model help](../man/ratingScale.Rd) and [planning help](../man/generalizability.Rd) to preserve positional arguments and defaults. Add any new argument before `...` and document it. The check stops for an unexpected default, an option mismatch or missing argument documentation. Keep both public and internal aliases.

The JASP form supplies dynamic defaults for omitted arguments. The public 0.1.0 argument order is preserved. In some development builds the fourth argument of `ratingScale()` was `categoryUse`. In 0.2.0 it is `commonPlan`. If your script used positional options from a development build, supply names such as `categoryUse = TRUE` before running it. The R argument `version` refers to the JASP syntax, independently of the package version.

### Update translations

After editing Japanese translations, rebuild the QML catalog with `lrelease po/QML-ja.po -qm inst/qml/translations/jaspMfrmr-ja.qm` and the R catalog with `msgfmt --check po/R-ja.po -o inst/po/ja/LC_MESSAGES/R-jaspMfrmr.mo`.

## Test saved analyses

With the test dependencies installed and jaspTools configured, run `Rscript tests/testthat.R` from the checkout. The tests reopen the distributed examples and a panel comparison saved in 0.1.0. To regenerate full table expectations from the examples, run `Rscript tools/generate-example-tests.R`. It prints the directory containing the generated files.

When building a Desktop bundle, use the `jaspBase` and `jaspGraphs` commits recorded together in `renv.lock`. After installing the bundle, run `python3 tools/check-wright-map.py /path/to/JASP`. It turns on the Wright map in a copy of the speaking example, checks that Desktop saved a new PNG, and reopens the file.
