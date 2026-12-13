# Security policy

This repository is the PyPI-backed pre-commit hook for [glsec](https://github.com/glsec/glsec). Report a security problem in it, or in glsec itself, as described in [glsec's security policy](https://github.com/glsec/glsec/blob/main/SECURITY.md), through a private vulnerability report and not a public issue.

The hook only installs published releases: [`scripts/update.sh`](scripts/update.sh) checks each file of a glsec version on PyPI against the PyPI attestation of glsec's publishing workflow before a tag is created, and no token from the glsec repository is used. See the [README](README.md) for how tags are made.
