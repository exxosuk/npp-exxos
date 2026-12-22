#!/bin/bash
# package.sh - makes the installer and the portable zip.
# Triggered by: .github/workflows/exxos-build.yml, or run by hand after build.sh.
# Needs: nsis, zip. Reads: PowerEditor/gcc/bin.gcc.x86_64, LICENSE, exxos/installer.nsi.
# Writes: exxos/out/npp-exxos-<version>-<build>-setup-x64.exe, ...-portable-x64.zip and version.txt.
# Used by: the workflow. The files, version.txt included, are also copied by hand to the downloads branch.
# version.txt is what "Update Notepad++" reads (ExxosUpdate.h), so copy it last.
set -e
cd "$(dirname "$0")/.."
VER=$(grep -m1 'define VERSION_PRODUCT_VALUE' PowerEditor/src/resource.h | sed 's/.*L"\([0-9.]*\).*/\1/')
BUILD=$(grep -m1 'define NPP_EXXOS_BUILD' PowerEditor/src/ExxosVersion.h | cut -d'"' -f2)
OUT=$PWD/exxos/out; BIN=$PWD/PowerEditor/gcc/bin.gcc.x86_64; NAME=npp-exxos-$VER-$BUILD
[ -f "$BIN/notepad++.exe" ] || { echo "Run exxos/build.sh first"; exit 1; }
rm -rf "$OUT"; mkdir -p "$OUT/app"
cp -r "$BIN/." "$OUT/app/"; cp LICENSE "$OUT/app/LICENSE"; cp exxos/README-exxos.txt "$OUT/app/"
# doLocalConf.xml makes a portable copy; the installer must not have it, or it would ignore the user's settings
cp -r "$OUT/app" "$OUT/$NAME"; (cd "$OUT"; zip -qr9 "$NAME-portable-x64.zip" "$NAME"); rm -rf "$OUT/$NAME" "$OUT/app/doLocalConf.xml"
case $VER in *.*.*.*) V4=$VER;; *.*.*) V4=$VER.0;; *) V4=$VER.0.0;; esac
makensis -V2 -DVER="$VER" -DVER4="$V4" -DBUILD="$BUILD" -DAPP="$OUT/app" -DOUTFILE="$OUT/$NAME-setup-x64.exe" exxos/installer.nsi
rm -rf "$OUT/app"; echo "$VER-$BUILD" > "$OUT/version.txt"; ls -la "$OUT"
