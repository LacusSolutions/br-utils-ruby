---
id: lint-config
title: Lint and format configuration
scope: .rubocop.yml, Rakefile, lib/rake/lint_tasks.rake, .githooks/
triggers:
  - changing the shared RuboCop configuration
  - modifying lint Rake tasks
  - understanding how lint runs per-package vs root
  - editing git hooks
---

# lint-config

Manage the lint and format setup for br-utils-ruby packages. The shared RuboCop setup, run commands, and hook behavior are documented in [`docs/lint.md`](../docs/lint.md). All paths are relative to the repo root.

## Repository constraints

- **Do not duplicate lint config in packages.** Shared config lives in root `.rubocop.yml`; lint tasks live in `lib/rake/lint_tasks.rake`.
- **Do not add per-package `.rubocop.yml` files.** Every package shares the root config.
- Lint and format config changes are **dev-only**: they do not require a CHANGELOG entry.
- `rake lint` runs one RuboCop pass from the **ruby/** root over the whole tree; there is no per-package lint invocation in CI.

## When to edit the shared config

- **Edit `.rubocop.yml` / `lib/rake/lint_tasks.rake`** only when the change applies to **all** packages (e.g. raising line length, enabling a new cop).
- **Add a package-level override** only when a package genuinely cannot follow the root config. Document the reason in the package's `AGENTS.md`.

## Checklist

- [ ] No per-package `.rubocop.yml` or `.standard.yml` added
- [ ] `rake lint` passes from the root
- [ ] Config change applies uniformly to all packages
- [ ] No CHANGELOG entry added for lint/format config changes

## Package-level overrides

Before applying this harness, check whether the target package defines `packages/<pkg>/AGENTS.md` or `packages/<pkg>/.agents/`. If either exists and contradicts this file on the same topic, **follow the package-level instruction** (see [`README.md`](README.md#instruction-precedence)).

## Reference

| Concern | Path |
|---------|------|
| Lint setup and hooks | [`docs/lint.md`](../docs/lint.md) |
| RuboCop config | `.rubocop.yml` |
| Lint tasks | `lib/rake/lint_tasks.rake` |
| CLI entry | `rake lint`, `rake format` |
| Git hooks | `.githooks/` |
| Commit linter | `lib/commit_lint.rb`, `bin/commit-lint` |
