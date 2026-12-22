#!/bin/bash
# build.sh - compiles the 64-bit program from this source tree.
# Triggered by: the GitHub workflows in .github/workflows/exxos-*.yml, or run by hand on Ubuntu 24.04.
# Needs: make, g++-mingw-w64-x86-64-posix. This compiler's output has been tried on Windows 7.
# Reads: this source tree. Writes: PowerEditor/gcc/bin.gcc.x86_64 (program) and PowerEditor/src/NppLibsVersion.h (put back afterwards).
# Used by: package.sh, which needs its output.
set -e
cd "$(dirname "$0")/.."
v() { grep -m1 "^#define $2 " "$1" | cut -d'"' -f2; }
H=PowerEditor/src/NppLibsVersion.h
# The official project makes this file with a Windows batch file
printf '// NppLibsVersion.h\n#define NPP_SCINTILLA_VERSION "%s"\n#define NPP_LEXILLA_VERSION "%s"\n#define NPP_BOOST_REGEX_VERSION "%s"\n' \
  "$(v scintilla/win32/ScintRes.rc VERSION_SCINTILLA)" "$(v lexilla/src/LexillaVersion.rc VERSION_LEXILLA)" "$(v boostregex/boost/version.hpp BOOST_LIB_VERSION)" > $H
trap 'git checkout -q -- PowerEditor/src/NppLibsVersion.h 2>/dev/null || true' EXIT
T=x86_64-w64-mingw32
# STRSAFE_NO_DEPRECATE: works round a header clash in Ubuntu's MinGW (RunDlg.cpp)
make -C PowerEditor/gcc CROSS_COMPILE= CXX="$T-g++-posix -DSTRSAFE_NO_DEPRECATE" RC=$T-windres AR=$T-ar RANLIB=$T-ranlib \
     WINDRES=$T-windres PREBUILD_EVENT_CMD=true NUMBER_OF_PROCESSORS="$(nproc)"
