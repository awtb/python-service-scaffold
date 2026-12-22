#!/bin/bash

set -euo pipefail

echo "Checking Alembic migration filenames..."

invalid_names=$(
  find migrations/versions -maxdepth 1 -type f -name '*.py' -exec basename {} \; |
    grep -Ev '^[0-9]{4}-[0-9]{2}-[0-9]{2}_[[:alnum:]]+_.+\.py$' || true
)

if [ -n "$invalid_names" ]; then
  echo "Migration filenames must match YYYY-MM-DD_<revision>_<slug>.py:"
  echo "$invalid_names"
  exit 1
fi

echo "Checking the Alembic migration graph has a single head..."

heads=$(uv run alembic heads)
count=$(printf '%s\n' "$heads" | grep -c . || true)

if [ "$count" -gt 1 ]; then
  echo "Found $count Alembic heads; run 'alembic merge heads' before deploying:"
  echo "$heads"
  exit 1
fi

echo "Alembic heads OK: ${heads:-no migrations yet}"
