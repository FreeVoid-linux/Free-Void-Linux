#!/usr/bin/env bash
# FreeVoid package builder: ./build.sh pkg1 pkg2 ...   (builds in the given order)
set -uo pipefail
# be gentle with the desktop: lowest CPU and disk priority
# hard caps via a user systemd scope (cgroups): heavy builds froze the desktop before
if [ -z "${FV_NICED:-}" ]; then
  exec systemd-run --user --scope --quiet -p CPUQuota=400% -p MemoryHigh=4G -p MemoryMax=5G -p IOWeight=10 \
    env FV_NICED=1 nice -n 19 ionice -c 3 "$0" "$@"
fi
VP=~/FreeVoid/void-packages; PK=~/FreeVoid/pkgs
export PATH=~/FreeVoid/tools/xbps-static/usr/bin:$PATH XBPS_ARCH=x86_64
cd "$VP"
mkdir -p common/freevoid && cp -r "$PK/common/freevoid/." common/freevoid/
for n in "$@"; do
  rm -rf "srcpkgs/$n"; cp -r "$PK/srcpkgs/$n" "srcpkgs/$n"
  # subpackage symlinks (e.g. foo-devel -> foo)
  [ -f "$PK/srcpkgs/$n/.subpkgs" ] && for s in $(cat "$PK/srcpkgs/$n/.subpkgs"); do ln -sfn "$n" "srcpkgs/$s"; done
  ./xbps-src clean "$n" >/dev/null 2>&1
  echo "===== BUILD $n $(date +%T)"
  ok=0
  for try in 1 2 3; do
    if ./xbps-src pkg "$n" < <(yes) > "$PK/logs/$n.log" 2>&1; then ok=1; break; fi
    lines=$(grep -oP 'common/shlibs with this line: "\K[^"]+' "$PK/logs/$n.log" | sort -u)
    [ -z "$lines" ] && break
    while read -r l; do so=${l%% *}; base=${so%%.so*}.so
      awk -v b="$base." 'index($1,b)!=1' common/shlibs > common/shlibs.new && mv common/shlibs.new common/shlibs
      echo "$l" >> common/shlibs; echo "      registered $l"; done <<<"$lines"
  done
  [ $ok = 1 ] || { echo "!!!!! FAILED $n (see logs/$n.log)"; grep -E "ERROR|error:" "$PK/logs/$n.log" | head -25; exit 1; }
  # register provided shared libs so later packages can depend on them
  for f in hostdir/binpkgs/$n-*.x86_64.xbps; do
    v=$(basename "$f" .x86_64.xbps)
    for so in $(xbps-query --repository=hostdir/binpkgs -p shlib-provides "$n" 2>/dev/null); do
      base=${so%%.so*}.so; awk -v b="$base." 'index($1,b)!=1' common/shlibs > common/shlibs.new && mv common/shlibs.new common/shlibs
      echo "$so $v" >> common/shlibs; echo "      shlib $so"
    done
  done
  echo "===== OK $n"
done
# re-sign the repository after every build
K=~/FreeVoid/keys/freevoid-private.pem
if [ -f "$K" ]; then
  xbps-rindex --privkey "$K" --sign --signedby "FreeVoid <freevoid@localhost>" "$VP/hostdir/binpkgs" >/dev/null
  xbps-rindex --privkey "$K" --sign-pkg "$VP"/hostdir/binpkgs/*.xbps >/dev/null
  echo "===== repo signed"
fi
