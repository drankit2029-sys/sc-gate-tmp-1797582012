#!/usr/bin/env bash
# Builds the web app without the CanvasKit CDN.
#
# A plain `flutter build web` fetches CanvasKit from Google's CDN at runtime,
# which contacts Google before any consent decision. Every web build must use
# this script (or pass the same flag), and the web CI job runs it.
set -euo pipefail
cd "$(dirname "$0")/.."
exec flutter build web --no-web-resources-cdn "$@"
