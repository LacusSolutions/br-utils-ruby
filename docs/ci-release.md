# CI and release

This page documents the CI and release workflows in `.github/workflows/`. Releases and publishing are maintainer-only: contributors never run `rake release`, `gem push`, create GitHub Releases, or push git tags.

## CI workflow (`.github/workflows/ci.yml`)

Triggered on every push to any branch and on `workflow_dispatch`.

### Discovery step

CI first **dynamically discovers** packages by scanning `packages/*/`:

- A package joins the **test** matrix if it has both a `*.gemspec` and a `tests/` directory.

Adding a new package is picked up automatically once it has a gemspec and `tests/`.

### Matrix jobs

| Job | Workflow | Matrix |
|-----|----------|--------|
| Lint | `.github/workflows/.lint.yml` | Ruby `[3.1, 3.2, 3.3, 3.4, 4.0]` (repo-wide RuboCop) |
| Test | `.github/workflows/.test.yml` | `packages × Ruby [3.1, 3.2, 3.3, 3.4, 4.0]` |
| Monorepo DAG | inline | Ruby 3.2: `bundle exec rake monorepo:check_cycles` |

Lint is **not** per-package; one RuboCop run covers the whole tree per Ruby version. Tests `cd packages/<pkg> && bundle install && bundle exec rake test`.

## Release workflow (`.github/workflows/release.yml`)

Triggered by **manual `workflow_dispatch`** only. Inputs: `package` (required, the **folder** name, e.g. `commons` for gem `br-utils-commons`) and `version` (optional, defaults to the latest section in `CHANGELOG.md`).

Steps:
1. Run lint + test for the package (reusable workflows; min/max Ruby from repo variables).
2. Prepare release notes from `packages/<pkg>/CHANGELOG.md` via `bin/release-notes` (writes `.release/<pkg>@X.Y.Z.md`, keyed by the package folder); read the gem name from the package's `*.gemspec`.
3. Validate git state: the tag `<gem-name>@X.Y.Z` must not already exist, and a `<pkg>/main` branch must exist.
4. Write the version into `packages/<pkg>/src/<gem-name>/version.rb`, then build and publish via `rubygems/release-gem` (OIDC trusted publishing).
5. Create a GitHub Release with tag `<gem-name>@X.Y.Z` (marked pre-release when the version contains a letter, e.g. `1.2.3.rc1`).

The workflow input, release-notes file, package directory in the version-file path, and subtree branch use the **package folder name**; the gemspec lookup also uses the folder. The gem name is read from that gemspec and used for the tag, release title, RubyGems name, and the `src/<gem-name>/` directory in the version-file path.

If you need to release a package, ask the developer.

## Other workflows

| Workflow | Trigger | Purpose |
|----------|---------|---------|
| `subtrees-sync.yml` | push to `main` | Sync each package to its `<pkg>/main` branch |
| `license-update.yml` | LICENSE change | Propagate root `LICENSE` to packages |
| `pr-author-assign.yml` | PR opened, reopened or updated (branches of this repo only) | Auto-assign the PR author |

## Local validation commands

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

## Editing workflow files

Edit `.github/workflows/*.yml` only when:
- Adding a new job or check required by a tooling decision.
- Bumping a pinned action version (actions are pinned by SHA) after developer approval.
- Fixing a broken workflow step.

Workflow file changes are dev-only and do **not** require a CHANGELOG entry. Keep edits within `.github/workflows/` and never add secrets, tokens, or credentials to workflow files.

## Reference

| Concern | Path |
|---------|------|
| CI entry | `.github/workflows/ci.yml` |
| Reusable lint workflow | `.github/workflows/.lint.yml` |
| Reusable test workflow | `.github/workflows/.test.yml` |
| Release workflow | `.github/workflows/release.yml` |
| Subtree sync | `.github/workflows/subtrees-sync.yml` |
| Release-notes CLI | `bin/release-notes` |
| Changelog format | [changelogs.md](./changelogs.md) |
