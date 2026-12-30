---
id: ci-release
title: CI and release awareness
scope: .github/workflows/
triggers:
  - editing CI or release workflow files
  - understanding the build and test pipeline
  - verifying local changes before claiming done
  - investigating a CI failure
---

# ci-release

This harness covers CI and release awareness. The full pipeline, matrix, and release steps are documented in [`docs/ci-release.md`](../docs/ci-release.md). Agents do **not** run releases or publish. All paths are relative to the repo root.

## Repository constraints

- **Do not run** `rake release`, `gem push`, create GitHub Releases, or push git tags. Only the developer (via the release workflow) does that.
- CI workflow edits must stay within `.github/workflows/`.
- Do not add secrets, tokens, or credentials to workflow files.
- Before claiming any implementation task is done, validate locally with the commands in [Local validation](#local-validation).
- Workflow file changes are dev-only and do **not** require a CHANGELOG entry.

## Local validation

Run these from the repo root before declaring any implementation task complete:

```bash
# CI-equivalent
rake lint
rake monorepo:check_cycles
rake monorepo:each[test]

# Isolated to one package
cd packages/<pkg> && bundle exec rake test
```

If any command fails, fix the issue before marking the task done.

## When to edit workflow files

Edit `.github/workflows/*.yml` only when:
- Adding a new job or check required by a tooling decision.
- Bumping a pinned action version (actions are pinned by SHA) after developer approval.
- Fixing a broken workflow step.

## Reference

| Concern | Path |
|---------|------|
| CI pipeline and release workflow | [`docs/ci-release.md`](../docs/ci-release.md) |
| CI entry | `.github/workflows/ci.yml` |
| Reusable lint workflow | `.github/workflows/.lint.yml` |
| Reusable test workflow | `.github/workflows/.test.yml` |
| Release workflow | `.github/workflows/release.yml` |
| Subtree sync | `.github/workflows/subtrees-sync.yml` |
| Release-notes CLI | `bin/release-notes` |
| Changelog harness | [`changelogs.md`](changelogs.md) |
