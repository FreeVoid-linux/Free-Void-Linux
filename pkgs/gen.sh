#!/usr/bin/env bash
# gen.sh <list-file> : generate templates from name|version|url|build_style|hostmakedepends|makedepends|license|desc|extra
cd ~/FreeVoid/pkgs
gen(){ IFS='|' read -r n v url bs hmd md lic desc extra <<<"$1"
  real=${url//\$\{version\}/$v}; f=~/FreeVoid/upstream/dist/$n-$v.tar.gz
  [ -s "$f" ] || curl -fsSL "$real" -o "$f" || { echo "DOWNLOAD FAIL $n"; return; }
  sum=$(sha256sum "$f" | cut -d' ' -f1); mkdir -p srcpkgs/$n
  { echo "# Template file for '$n'"; echo "pkgname=$n"; echo "version=$v"; echo "revision=1"; echo "build_style=$bs"
    [ -n "$extra" ] && echo "$extra"
    [ -n "$hmd" ] && echo "hostmakedepends=\"$hmd\""; [ -n "$md" ] && echo "makedepends=\"$md\""
    echo "short_desc=\"$desc\""; echo 'maintainer="FreeVoid <freevoid@localhost>"'; echo "license=\"$lic\""
    echo "homepage=\"${real%/archive/*}\""; echo "distfiles=\"$url\""; echo "checksum=$sum"
    echo; echo "post_install() {"; echo "	[ -f LICENSE ] && vlicense LICENSE || true"; echo "}"; } > srcpkgs/$n/template
  echo "ok $n $v"; }
while read -r line; do [ -n "$line" ] && gen "$line"; done < "$1"
