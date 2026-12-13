# glsec-pre-commit

A [pre-commit](https://pre-commit.com/) hook for [glsec](https://github.com/glsec/glsec), the security linter for GitLab CI/CD pipelines, that installs glsec's prebuilt wheel from [PyPI](https://pypi.org/project/glsec/). It needs neither a Go toolchain nor Docker, and the first install takes seconds.

```yaml
repos:
  - repo: https://github.com/glsec/glsec-pre-commit
    rev: v1.31.0
    hooks:
      - id: glsec
```

Each tag `vX.Y.Z` installs glsec `X.Y.Z`. The hook runs on every `.gitlab-ci.yml`; give glsec's flags with `args:`, for example `args: [--strict]`. The [other hook variants](https://github.com/glsec/glsec/blob/main/docs/ci-integration.md#pre-commit-hook) (built from source, system binary, Docker) live in the glsec repository.

## How it is updated

[`update.yml`](.github/workflows/update.yml) runs daily and after each glsec release. For a version that has no tag yet, it:

1. checks that every file of that version on PyPI carries a [PyPI attestation](https://docs.pypi.org/attestations/) from glsec's own publishing workflow (`glsec/glsec`, `pypi.yml`, environment `pypi`), in [`scripts/update.sh`](scripts/update.sh);
2. installs this repository into a fresh virtualenv, as pre-commit does, and scans a test pipeline ([`scripts/test.sh`](scripts/test.sh));
3. commits the new `setup.py` through GitHub's contents API (signed by GitHub) and tags it.

Tags are never moved or deleted: a repository ruleset blocks it. No token from the glsec repository is used.

## License

Apache-2.0, like glsec.
