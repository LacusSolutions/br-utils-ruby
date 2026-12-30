---
id: public-api
title: Public API change coordination
scope: packages/*/src/, packages/*/tests/, packages/*/README.md, packages/*/CHANGELOG.md
triggers:
  - adding, removing, or renaming a public class or method
  - changing a method, constructor, or helper signature
  - adding or changing options or defaults
  - changing a package's exported surface
  - behavior changes visible to package consumers
  - reviewing a PR that modifies the public API
---

# public-api

This is a meta-checklist harness. When a change touches the public API of any `packages/*` package, use this file as the coordination checklist: it ties together the specialized harnesses that each govern one artifact type. The definition of a public API change, the decision flow, and the aggregator cascade are in [`docs/public-api.md`](../docs/public-api.md). All paths are relative to the repo root.

## Coordinated artifacts checklist

For every public API change, work through the following in order:

| # | Artifact | Harness |
|---|----------|---------|
| 1 | Source (`src/`) changes + `errors.rb` + `types.rb` | [`package-arch.md`](package-arch.md), [`errors.md`](errors.md) |
| 2 | YARD on all changed/new symbols | [`yard.md`](yard.md) |
| 3 | Behavior specs | [`unit-tests.md`](unit-tests.md) |
| 4 | README update (options table, usage example, error docs) | [`readme-docs.md`](readme-docs.md) |
| 5 | CHANGELOG entry | [`changelogs.md`](changelogs.md) |
| 6 | Gemspec `add_dependency` / `required_ruby_version` (if changed) | [`packaging.md`](packaging.md), [`dependencies.md`](dependencies.md) |
| 7 | Domain parity check (if `cpf-*` / `cnpj-*`) | [`domain-parity.md`](domain-parity.md) |
| 8 | Aggregator cascade (if a sub-package changed) | [`aggregator-package.md`](aggregator-package.md) |

> There is no separate "distribution test" step: the require contract is validated by `require '<gem>'` in the behavior specs plus RuboCop. When a symbol is added/removed, update the entry-file YARD public-API list and any spec that requires it.

## Before starting

1. Identify all packages affected (direct change + any aggregator that wraps the changed package).
2. For each affected package, run through the 8-step checklist above.
3. Do not mark a task complete until every artifact step is verified or explicitly skipped with a reason.

## Checklist

- [ ] All `src/` changes implemented per [`package-arch.md`](package-arch.md)
- [ ] Errors follow [`errors.md`](errors.md)
- [ ] YARD updated on all changed symbols per [`yard.md`](yard.md)
- [ ] Behavior specs added or updated in `tests/`
- [ ] README updated if an option, default, or public behavior changed
- [ ] CHANGELOG entry added unless the change is entirely dev-only
- [ ] Gemspec `add_dependency` / `required_ruby_version` updated if needed
- [ ] Domain parity check done if the change is in `cpf-*` or `cnpj-*`
- [ ] Aggregator packages updated if a new symbol needs re-exporting or delegating

## Package-level overrides

Before applying this harness, check whether the target package defines `packages/<pkg>/AGENTS.md` or `packages/<pkg>/.agents/`. If either exists and contradicts this file on the same topic, **follow the package-level instruction** (see [`README.md`](README.md#instruction-precedence)).
