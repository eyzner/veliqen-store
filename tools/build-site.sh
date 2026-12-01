#!/usr/bin/env bash
# The store's site: the three catalogs, store.json and every published file, in _site/.
set -euo pipefail
cd "$(dirname "$0")/.."
java -jar tools/owl.jar index .
java -jar tools/owl.jar index . --apps
java -jar tools/owl.jar index . --themes
rm -rf _site
mkdir -p _site
cp index.json apps.json themes.json store.json _site/
for d in widgets apps themes; do
    [ -d "$d" ] && cp -r "$d" _site/
done
touch _site/.nojekyll
echo "site: $(find _site -type f | wc -l) files"
