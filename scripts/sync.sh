#!/bin/sh
# Copy the logo and the agent skill from the cad-to-bom repo (a sibling checkout by default).
set -eu
src=${1:-../cad-to-bom}
here=$(cd "$(dirname "$0")/.." && pwd)
cp "$src"/brand/logo-mark.svg "$src"/brand/logo-lockup.svg "$src"/brand/logo-wordmark.svg "$here/public/brand/"
cp "$src"/skills/cad-to-bom/SKILL.md "$here/public/skill/SKILL.md"
echo "synced from $src"
