#!/usr/bin/env bash
# Fails if module code changed without an approved plan in the same pull request.
set -euo pipefail # stop on any error, unset variable or failed pipe

base="${1:-origin/main}" # what to compare against; origin/main if not given

# List module files changed since this branch left the base
code=$(git diff --name-only "$base...HEAD" -- modules)

if [ -z "$code" ]; then # -z means "is empty"
  echo "PASS: no module code changed, so no plan is needed."
  exit 0 # 0 means success
fi

# List plan files added or edited in this branch (deleted ones don't count)
plans=$(git diff --name-only --diff-filter=AM "$base...HEAD" -- 'plans/*.md')

if [ -z "$plans" ]; then
  echo "FAIL: module code changed, but there is no plan in plans/."
  exit 1 # anything except 0 means failure
fi

# Check every plan in the pull request, one at a time
while IFS= read -r plan; do
  # Get the first word under the "## Status" heading
  status=$(awk '/^## Status/ {found=1; next} found && NF {print $1; exit}' "$plan")

  if [ "$status" != "APPROVED" ]; then
    echo "FAIL: $plan has status '${status:-missing}', not APPROVED."
    exit 1
  fi
  echo "PASS: $plan is approved."
done <<< "$plans"