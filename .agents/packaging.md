---
id: packaging
title: Packaging, build, and publish
scope: packages/*/*.gemspec, packages/*/src/**/version.rb, lib/rake/gem_tasks.rake
triggers:
  - editing a package gemspec
  - changing require_paths, files, or metadata
  - building, versioning, or publishing a gem
---

# packaging

Manage gemspecs, builds, versioning, and publishing for br-utils-ruby packages. Gemspec anatomy, build commands, and version rules are documented in [`docs/packaging.md`](../docs/packaging.md). All paths are relative to the repo root.

## Repository constraints

- Every package has one hyphenated `*.gemspec` named after the gem next to a `src/` layout (`require_paths = ["src"]`); the foundation gemspec is `packages/commons/br-utils-commons.gemspec`.
- **Do not run `rake release` or `gem push`**: publishing to RubyGems is the developer's responsibility (see [`ci-release.md`](ci-release.md)).
- `<Pkg>::VERSION` is a **placeholder** (`'0.0.0'`) in `src/<gem>/version.rb`. The real version is written in at publish time by the release workflow. Do **not** bump `version.rb`.
- Do not commit build artifacts (`*.gem`, `pkg/`). They are ignored.
- The build is driven by `lib/rake/gem_tasks.rake`: do not hand-roll a different layout or invoke `gem build` with ad-hoc flags unless debugging.

## Public-API-relevant keys

Changes to `spec.name`, `required_ruby_version`, or runtime `add_dependency` are **public API**; coordinate through [`public-api.md`](public-api.md) and add a CHANGELOG entry. Changes to `add_development_dependency`, metadata test flags, or file lists that do not drop `src/` are dev-only.

## Checklist

- [ ] `spec.name` matches the intended RubyGems name (equals the folder except `commons` → `br-utils-commons`)
- [ ] `spec.version` reads `<Namespace>::VERSION`; source `VERSION` left as `'0.0.0'`
- [ ] `required_ruby_version = '>= 3.1'`
- [ ] `require_paths = ['src']`; `spec.files` includes `src/**/*` plus LICENSE / READMEs / CHANGELOG
- [ ] Runtime `add_dependency` follows [`dependencies.md`](dependencies.md)
- [ ] `bundle exec rake build` succeeds from the package directory
- [ ] Public-API-relevant gemspec changes have a CHANGELOG entry

## Package-level overrides

Before applying this harness, check whether the target package defines `packages/<pkg>/AGENTS.md` or `packages/<pkg>/.agents/`. If either exists and contradicts this file on the same topic, **follow the package-level instruction** (see [`README.md`](README.md#instruction-precedence)).

## Reference

| Concern | Path |
|---------|------|
| Gemspec anatomy and build commands | [`docs/packaging.md`](../docs/packaging.md) |
| Canonical leaf gemspec | `packages/cnpj-gen/cnpj-gen.gemspec` |
| Foundation gemspec | `packages/commons/br-utils-commons.gemspec` |
| Shared gem tasks | `lib/rake/gem_tasks.rake` |
| Release-notes CLI | `bin/release-notes` |
