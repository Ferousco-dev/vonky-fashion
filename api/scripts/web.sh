#!/bin/sh
# Builds the browser app and puts it where the API serves it, at /app/.
# Run from api/:  sh scripts/web.sh
set -e
cd "$(dirname "$0")/../../app"
flutter build web --release --base-href /app/ --no-web-resources-cdn
cd ../api
rm -rf site/app
mkdir -p site
cp -R ../app/build/web site/app
# Parts the browser never asks for in this kind of build.
rm -rf site/app/canvaskit/skwasm* site/app/canvaskit/*.symbols site/app/canvaskit/chromium/*.symbols
find site/app -name ".DS_Store" -delete
