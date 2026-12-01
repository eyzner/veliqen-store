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
# Stars and reviews: the comments in the store's "Review: <kind>:<id>" issues, read as data only.
if [ -n "${GH_TOKEN:-}" ] && [ -n "${GITHUB_REPOSITORY:-}" ]; then
    gh api --paginate "repos/$GITHUB_REPOSITORY/issues?state=all&per_page=100" \
        --jq '.[] | select(.pull_request == null) | select(.title | startswith("Review: ")) | {number, title}' > review-issues.jsonl
    gh api --paginate "repos/$GITHUB_REPOSITORY/issues/comments?per_page=100" \
        --jq '.[] | {issue: (.issue_url | split("/") | last | tonumber), login: .user.login, bot: (.user.type == "Bot"), body, updated: .updated_at}' > review-comments.jsonl
    java -jar tools/owl.jar ratings review-issues.jsonl review-comments.jsonl blocked.txt _site
    rm -f review-issues.jsonl review-comments.jsonl
fi
touch _site/.nojekyll
echo "site: $(find _site -type f | wc -l) files"
