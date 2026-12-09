#!/usr/bin/env bash
set -euo pipefail
# Run locally in this project after `gh auth login`.
# Creates a NEW public repository; refuses an existing repository.
biolean_name="${1:-biolean-review}"
if [[ ! "$biolean_name" =~ ^[a-zA-Z0-9_.-]+$ ]]; then
  echo 'Use a repository name without an owner or slash.' >&2
  exit 1
fi
cd "$(dirname "$0")/.."
gh auth status
biolean_owner="$(gh api user --jq .login)"
biolean_repo="$biolean_owner/$biolean_name"
if gh repo view "$biolean_repo" >/dev/null 2>&1; then
  echo "Repository already exists: $biolean_repo. No changes were made." >&2
  exit 1
fi
if [[ -d .git ]]; then
  echo 'Run this bootstrap from the source ZIP extracted into a new directory (no existing .git).' >&2
  exit 1
fi
python3 - "$biolean_repo" <<'PY'
import json, pathlib, sys
p = pathlib.Path('data/config.json')
data = json.loads(p.read_text())
data['repository'] = sys.argv[1]
p.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n')
PY
git init -b main
git add .
git commit -m "Initial BioLean Review corpus and static review site"
gh repo create "$biolean_repo" --public --description 'Biological models and claims in Lean, with source-aware community review' --source=. --remote=origin
git push -u origin main
gh api --method POST "repos/$biolean_repo/pages" -f build_type=workflow
gh workflow run verify-pages.yml --repo "$biolean_repo"
printf 'Created repository: https://github.com/%s\n' "$biolean_repo"
printf 'Check deployment: gh run list --repo %s\n' "$biolean_repo"
