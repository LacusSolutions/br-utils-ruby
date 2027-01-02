---
id: dependencies
title: Dependency policy
scope: packages/*/*.gemspec, Gemfile, config/gems.yml
triggers:
  - adding a new RubyGems dependency
  - adding a dev dependency or changing the root Gemfile
  - changing runtime dependency constraints
  - deciding whether a dependency is allowed
  - exploring the internal dependency graph
  - identifying downstream packages affected by a dep change
---

# dependencies

Manage dependencies in the br-utils-ruby monorepo following the rules below. The dependency DAG, version constraint conventions, and Gemfile layout are documented in [`docs/dependencies.md`](../docs/dependencies.md). All paths are relative to the repo root.

## Repository constraints

### Hard rules

- **Always ask the developer** before adding any new runtime or dev dependency to any package or the root. Do not assume approval is implied by any task description.
- Follow the strict **dependency direction**: upstream packages must not depend on downstream ones.

```
br-utils-commons → {cpf,cnpj}-dv → {cpf,cnpj}-{gen,val}
br-utils-commons → {cpf,cnpj}-fmt
br-utils-commons → {cpf,cnpj}-utilities
br-utils-commons → br-utilities
{cpf,cnpj}-{fmt,gen,val} → {cpf,cnpj}-utilities → br-utilities
```

`{cpf,cnpj}-fmt` do **not** depend on `-dv`. Reverse edges (e.g. `br-utils-commons` requiring `cnpj-fmt`) are forbidden.

- Shared dev tooling lives in the root `Gemfile`; do not add per-package RuboCop or other lint gems. Each package `Gemfile` lists `gemspec` plus a `:test` group (`rake`, `rspec`) only.
- Internal dependencies in the **gemspec** reference **published RubyGems versions**, never `path:`. Path overrides belong only in a package `Gemfile` when developing against unpublished local code.

### When developer approval is NOT needed

Bumping an **already-declared internal dependency** to a new published range that mirrors what a sibling package uses (e.g. raising `cnpj-dv` from `>= 2.0.0, < 2.1.0` to `>= 2.1.0, < 2.2.0` across packages) is safe to replicate without explicit approval. Verify the existing declaration before updating.

## Before changing dependencies

1. Check the target package `*.gemspec` `add_dependency` lines.
2. Check the root `Gemfile` and the package `:test` group to confirm shared tooling is not already available.
3. Identify downstream packages affected by an internal dep bump (see [`docs/dependencies.md`](../docs/dependencies.md#inspecting-internal-dependencies)).
4. Confirm the proposed edge respects dependency direction.
5. If the edge is new, update `config/gems.yml` and run `rake monorepo:check_cycles`.
6. If approval is needed, stop and ask; do not speculatively add the dependency.

## Changelog

Adding or bumping a runtime constraint in the gemspec is user-facing and requires a CHANGELOG entry (see [`changelogs.md`](changelogs.md)). Changing the root `Gemfile`, a package `:test` group, or `Gemfile.lock` does not.

## Package-level overrides

Before applying this harness, check whether the target package defines `packages/<pkg>/AGENTS.md` or `packages/<pkg>/.agents/`. If either exists and contradicts this file on the same topic, **follow the package-level instruction** (see [`README.md`](README.md#instruction-precedence)).

## Reference

| Concern | Path |
|---------|------|
| Dependency policy and version conventions | [`docs/dependencies.md`](../docs/dependencies.md) |
| Internal DAG | `config/gems.yml` |
| Cycle / order tasks | `rake monorepo:check_cycles`, `rake monorepo:order` |
| Root dev tooling | `Gemfile` |
| Package runtime deps | `packages/<pkg>/*.gemspec` `add_dependency` |
| Canonical package config | `packages/cnpj-gen/cnpj-gen.gemspec` |
