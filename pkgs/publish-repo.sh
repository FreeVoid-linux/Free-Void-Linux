#!/usr/bin/env bash
# Publish the current signed package repo to the GitHub release "repo-current",
# so FreeVoid systems get the updates via `freevoid-update`.
# Usage: ./publish-repo.sh   (after ./build.sh ... has rebuilt and re-signed packages)
set -euo pipefail
GH_REPO=FreeVoid-linux/Free-Void-Linux; TAG=repo-current
cd ~/FreeVoid/void-packages/hostdir/binpkgs
export XBPS_ARCH=x86_64
Q=~/FreeVoid/tools/xbps-static/usr/bin/xbps-query.static
mapfile -t PKGS < <("$Q" --repository="$PWD" -Rs '' | awk '{print $2}')
mapfile -t ONLINE < <(gh release view "$TAG" -R "$GH_REPO" --json assets --jq '.assets[].name')
UPLOAD=()
for p in "${PKGS[@]}"; do
  for f in "$p".*.xbps "$p".*.xbps.sig2; do
    [ -f "$f" ] || continue
    printf '%s\n' "${ONLINE[@]}" | grep -qxF "$f" || UPLOAD+=("$f")
  done
done
echo "new package files: ${#UPLOAD[@]}"
# packages first, index last, so clients never see an index pointing at missing files
[ ${#UPLOAD[@]} -gt 0 ] && nice -n 19 gh release upload "$TAG" -R "$GH_REPO" "${UPLOAD[@]}"
nice -n 19 gh release upload "$TAG" -R "$GH_REPO" --clobber x86_64-repodata
echo "published ${#PKGS[@]} packages"
