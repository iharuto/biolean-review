#!/usr/bin/env bash
set -euo pipefail
# Official Lean release, fixed to the version used to check this corpus.
biolean_install_dir="${BIOLEAN_TOOLCHAIN_DIR:-${TMPDIR:-/tmp}/biolean-toolchain}"
biolean_archive="$biolean_install_dir/lean-4.19.0-linux.tar.zst"
biolean_bin="$biolean_install_dir/lean-4.19.0-linux/bin"
mkdir -p "$biolean_install_dir"
if [[ ! -x "$biolean_bin/lean" ]]; then
  curl --fail --location --retry 3 --max-time 300 \
    https://github.com/leanprover/lean4/releases/download/v4.19.0/lean-4.19.0-linux.tar.zst \
    --output "$biolean_archive"
  echo "6fe3ce97a58f44e2b3567d455b994eacec5bfe9ae7774f2a573444480ba813fe  $biolean_archive" | sha256sum --check --strict
  tar --zstd -xf "$biolean_archive" -C "$biolean_install_dir"
fi
"$biolean_bin/lean" --version
if [[ -n "${GITHUB_PATH:-}" ]]; then
  echo "$biolean_bin" >> "$GITHUB_PATH"
else
  printf 'Lean binary directory: %s\n' "$biolean_bin"
fi
