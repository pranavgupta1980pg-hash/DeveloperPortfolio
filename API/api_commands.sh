#!/usr/bin/env bash
#
# api_commands.sh — fetch and inspect the Q3 API data with curl and jq.
#
# Author : Pranav Gupta (Roll 260160024)
# Course : BCA (AI & DS), K.R. Mangalam University
# Usage  : ./API/api_commands.sh
# Requires: curl, jq  (sudo apt install curl jq -y)
# ---------------------------------------------------------------------------

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

USERNAME="${GITHUB_USERNAME:-pranavgupta1980pg-hash}"

echo "==> Fetching GitHub profile: $USERNAME"
curl -sS -H "User-Agent: DeveloperPortfolio-Capstone" \
  -H "Accept: application/vnd.github+json" \
  "https://api.github.com/users/$USERNAME" \
  -o github_profile.json

echo "==> Four selected fields"
cat github_profile.json | jq '{name:.name, repos:.public_repos, followers:.followers, joined:.created_at}'

echo
echo "==> Fetching JSONPlaceholder posts"
curl -sS "https://jsonplaceholder.typicode.com/posts" -o sample_posts.json

echo "==> Number of posts"
cat sample_posts.json | jq length

echo
echo "==> HTTP status codes"
curl -sS -o /dev/null -w 'GET /users/%{http_code}\n' \
  -H "User-Agent: DeveloperPortfolio-Capstone" \
  "https://api.github.com/users/$USERNAME"
curl -sS -o /dev/null -w 'GET /missing-repo/%{http_code}\n' \
  -H "User-Agent: DeveloperPortfolio-Capstone" \
  "https://api.github.com/repos/$USERNAME/this-repo-does-not-exist"

echo
echo "Saved: $SCRIPT_DIR/github_profile.json"
echo "Saved: $SCRIPT_DIR/sample_posts.json"
