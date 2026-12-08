set -euo pipefail
stage=$1
src="$RUNNER_TEMP/engine-src"
mkdir -p "$src"
archive=renv/cellar/mfrmr/mfrmr_0.4.1.tar.gz
echo "21ec75e2555a44a8f2c8bf826fd952e515315c8e1e6ccde57641017d4136a208  $archive" | shasum -a 256 -c -
tar xzf "$archive" -C "$src"
r_headers="$R_HOME/include"
if [[ ! -f "$r_headers/R.h" ]]; then
  curl -fsSL --retry 3 https://cran.r-project.org/bin/macosx/big-sur-arm64/base/R-4.5.2-arm64.pkg -o "$src/r.pkg"
  pkgutil --expand-full "$src/r.pkg" "$src/expanded"
  r_headers=$(dirname "$(find "$src/expanded" -name R.h -type f | head -1)")
fi
test -f "$r_headers/R.h"
cpp_headers="$stage/cpp11/include"
if [[ ! -f "$cpp_headers/cpp11.hpp" ]]; then
  curl -fsSL --retry 3 https://cran.r-project.org/src/contrib/Archive/cpp11/cpp11_0.5.4.tar.gz -o "$src/cpp11.tar.gz"
  tar xzf "$src/cpp11.tar.gz" -C "$src"
  cpp_headers="$src/cpp11/inst/include"
fi
so="$stage/mfrmr/libs/mfrmr.so"
xcrun clang++ -arch arm64 -mmacosx-version-min=13.0 -std=c++17 -O2 -fPIC -bundle -undefined dynamic_lookup -I"$r_headers" -I"$cpp_headers" "$src"/mfrmr/src/*.cpp -L"$R_HOME/lib" -lR -o "$so"
codesign --force --sign - "$so"
otool -L "$so"
