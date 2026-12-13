#!/usr/bin/env bash
# Installs this repository the way pre-commit's python hooks do, into a fresh
# virtualenv, and runs the glsec it brings on a pipeline with a known finding.
set -euo pipefail

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

want=$(sed -n 's/.*"glsec==\([^"]*\)".*/\1/p' setup.py)
py=$(command -v python3 || command -v python)
"$py" -m venv "$work/venv"
bin="$work/venv/bin"
[[ -d $bin ]] || bin="$work/venv/Scripts"
"$bin/python" -m pip install --quiet .
got=$("$bin/glsec" --version)
if [[ $got != *"$want"* ]]; then
  echo "installed $got, want $want" >&2
  exit 1
fi

cat > "$work/.gitlab-ci.yml" <<'YAML'
test:
  image: alpine:latest
  script: [echo hi]
YAML
set +e
out=$(cd "$work" && "$bin/glsec" --no-repo-config .gitlab-ci.yml 2>&1)
rc=$?
set -e
if [[ $rc -ne 1 || $out != *GL001* ]]; then
  echo "expected a GL001 finding (exit 1), got exit $rc:" >&2
  echo "$out" >&2
  exit 1
fi
echo "glsec $want installs and scans"
