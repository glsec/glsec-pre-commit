#!/usr/bin/env bash
# Writes setup.py for a glsec version on PyPI, default the latest. Every file
# of that version must carry a PyPI attestation from glsec's own publishing
# workflow (glsec/glsec, pypi.yml, environment pypi), or nothing changes.
# Prints the version.
# Usage: scripts/update.sh [version]
set -euo pipefail

version=${1:-$(curl -fsS https://pypi.org/pypi/glsec/json | python3 -I -c 'import json,sys; print(json.load(sys.stdin)["info"]["version"])')}
if [[ ! $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "unexpected version: $version" >&2
  exit 1
fi

files=$(curl -fsS "https://pypi.org/pypi/glsec/$version/json" | python3 -I -c 'import json,sys; print("\n".join(u["filename"] for u in json.load(sys.stdin)["urls"]))')
if [[ -z $files ]]; then
  echo "glsec $version has no files on PyPI" >&2
  exit 1
fi
while read -r f; do
  curl -fsS "https://pypi.org/integrity/glsec/$version/$f/provenance" | python3 -I -c '
import json, sys
want = {"kind": "GitHub", "repository": "glsec/glsec", "workflow": "pypi.yml", "environment": "pypi"}
bundles = json.load(sys.stdin).get("attestation_bundles", [])
if not bundles or any({k: b["publisher"].get(k) for k in want} != want for b in bundles):
    sys.exit("'"$f"': not published by glsec/glsec pypi.yml")
'
done <<< "$files"

sed -i.bak "s/\"glsec==[^\"]*\"/\"glsec==$version\"/" setup.py
rm -f setup.py.bak
echo "$version"
