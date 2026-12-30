---
id: new-package
title: Scaffold a new package
scope: packages/
triggers:
  - adding a new package to the monorepo
  - scaffolding a new cpf-*, cnpj-*, or br-* package
  - creating a new workspace member
---

# new-package

Step-by-step checklist for adding a new package to the br-utils-ruby monorepo. Adding a package is a rare, high-blast-radius operation. The full step-by-step guide (directory structure, clone-from table, registration) is in [`docs/new-package.md`](../docs/new-package.md). All paths are relative to the repo root.

## Prerequisites

- **Developer approval is required** before adding any new package or dependency. Stop and confirm before starting. See [`dependencies.md`](dependencies.md).
- Identify the archetype (DV / Val / Fmt / Gen / Foundation / Aggregator), which determines the `src/` layout. See [`package-arch.md`](package-arch.md).
- Identify the canonical sibling to clone from per [`docs/new-package.md`](../docs/new-package.md#clone-from-table).

## Agent flow

1. Create the directory structure from [`docs/new-package.md`](../docs/new-package.md#step-1-create-the-directory-structure).
2. Copy gemspec, `Gemfile`, and `Rakefile` from the sibling archetype and update all package-specific fields per [`packaging.md`](packaging.md).
3. Register the gem in `config/gems.yml` and run `rake monorepo:check_cycles`.
4. Implement `src/` per [`package-arch.md`](package-arch.md), [`errors.md`](errors.md), and [`yard.md`](yard.md); leave `VERSION = '0.0.0'`.
5. Add `tests/` per [`unit-tests.md`](unit-tests.md).
6. Write `README.md` / `README.pt.md` per [`readme-docs.md`](readme-docs.md) and `CHANGELOG.md` with `## 1.0.0` per [`changelogs.md`](changelogs.md).
7. Add the commit scope to `lib/commit_lint.rb` `SCOPES` when the folder name is new (exceptions: `commons` maps to the `br-utils-commons` gem-name scope, `*-utilities` maps to `*-utils`, `br-utilities` maps to `br-utils`).

## Final checklist

- [ ] Directory structure matches the archetype
- [ ] Gemspec: correct `name`, `VERSION` attr, `required_ruby_version`, `src/` require path
- [ ] `Gemfile` + `Rakefile` copied from sibling
- [ ] `config/gems.yml` updated; `rake monorepo:check_cycles` passes
- [ ] `src/` implemented per [`package-arch.md`](package-arch.md) and [`errors.md`](errors.md)
- [ ] `tests/` implemented per [`unit-tests.md`](unit-tests.md)
- [ ] Internal `add_dependency` respects dependency direction
- [ ] `bundle exec rake test` passes in the package
- [ ] `rake lint` passes
- [ ] `README.md` and `README.pt.md` written (except foundation Portuguese)
- [ ] `CHANGELOG.md` created with initial `## 1.0.0` section
- [ ] Commit scope added to `lib/commit_lint.rb` if the folder name is new

## Package-level overrides

Before applying this harness, check whether a package-level `AGENTS.md` or `.agents/` directory was created for this package. If so, follow it over this file for any conflicting instructions (see [`README.md`](README.md#instruction-precedence)).
