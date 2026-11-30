#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

pattern='gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{70,}|AKIA[A-Z0-9]{16}|-----BEGIN ([A-Z0-9 ]+ )?PRIVATE KEY-----|_\|WARNING:-DO-NOT-SHARE-THIS'
if git grep -Il -E -e "$pattern" -- . ':!scripts/check-tracked-secrets.sh'; then
    echo "A tracked file contains a credential-like string. Review the listed paths."
    exit 1
else
    status=$?
    if [ "$status" -ne 1 ]; then exit "$status"; fi
fi
echo "No recognized credential patterns in tracked text."
