#!/usr/bin/env bash
# Usage: bash rebrand.sh path/to/NuvioTV   (needs branding/icon.png and branding/banner.png)
set -euo pipefail
APP_NAME="My TV"                 # no & < > | characters
APP_ID="com.yourname.mytv"
REPO="${GITHUB_REPOSITORY:-yourname/yourrepo}"
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$1"
RES=app/src/main/res
GRADLE=app/build.gradle.kts

# Name (all languages)
sed -i "s|\(<string name=\"app_name\">\)[^<]*<|\1$APP_NAME<|" $RES/values*/strings.xml

# Icons and banners, including the colour variants, at their original sizes
replace() { convert "$1" -resize "$(identify -format '%wx%h' "$2")!" "$2"; }
for f in $RES/mipmap-*/ic_launcher*.png $RES/drawable/ic_launcher.png; do replace "$HERE/branding/icon.png" "$f"; done
for f in $RES/mipmap-*/banner*.png $RES/drawable*/tv_banner.png; do replace "$HERE/branding/banner.png" "$f"; done

# Separate package ID, and in-app updates from your releases
sed -i "s|applicationId = \"com.nuvio.tv\"|applicationId = \"$APP_ID\"|" $GRADLE
sed -i "/\"GITHUB_OWNER\"/s|NuvioMedia|${REPO%/*}|; /\"GITHUB_REPO\"/s|NuvioTV|${REPO#*/}|" $GRADLE

# Fail loudly if upstream moved something
grep -q "$APP_ID" $GRADLE
grep -q "${REPO%/*}" $GRADLE
grep -q ">$APP_NAME<" $RES/values/strings.xml
