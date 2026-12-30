---
id: unit-tests
title: Package unit tests
scope: packages/*/tests/
triggers:
  - writing or updating unit tests
  - adding test coverage for new behavior
  - fixing failing tests
  - reviewing test changes
  - running package tests
---

# unit-tests

Write and maintain specs under `packages/<pkg>/tests/` using the established br-utils-ruby conventions. Runner, spec file roles, Better Specs style, and examples are documented in [`docs/unit-tests.md`](../docs/unit-tests.md). All paths are relative to the repo root.

## Repository constraints

- Use **RSpec** with Better Specs nesting (`describe` / `context` / `it`). Do not add other test frameworks (Minitest, test-unit, etc.).
- Specs live in `tests/` at the package root (never under `src/`), use the `.spec.rb` suffix and snake_case names, and require the installed gem (`require '<gem>'`), without `$LOAD_PATH` hacks.
- Each package `tests/spec_helper.rb` loads `../../../tests/spec_helper` and then `require`s the gem.
- Test-only changes are **dev-only**; do not add a changelog entry.
- No new test frameworks or dependencies without developer approval.
- Ruby specs mirror the JS, PHP, and Python reference suites; document any dropped or Ruby-specific cases in a comment at the top of the spec file.

## Before writing tests

1. Check for `packages/<pkg>/AGENTS.md` and `packages/<pkg>/.agents/`; apply overrides when present.
2. Read the source file(s) under test and list public behaviors, options, and error paths.
3. Skim existing specs in `packages/<pkg>/tests/` and match their structure, naming, and assertion style.
4. Identify the package archetype; only create or extend the spec files that archetype uses (see [`docs/unit-tests.md`](../docs/unit-tests.md#package-archetypes)).

## Running tests

| Goal | Command |
|------|---------|
| All packages (build order) | `rake monorepo:each[test]` |
| Root tooling specs (`tests/commit_lint`, `tests/release_notes`) | `rake test` |
| Single package | `cd packages/cnpj-gen && bundle exec rake test` |

CI discovers packages that have both a `*.gemspec` and a `tests/` directory (see [`ci-release.md`](ci-release.md)).

## Checklist

- [ ] New behavior has at least one focused `it` in the appropriate `*.spec.rb`.
- [ ] Error paths covered: misuse (`raise`), domain (`raise`), length failures (`on_fail`), invalid options.
- [ ] Options spec covers defaults and all validation branches.
- [ ] `errors.spec.rb` verifies inheritance chain, message, and structured attributes.
- [ ] Style matches siblings: nested `describe` / `context` / `it`, `require 'spec_helper'`.
- [ ] `bundle exec rake test` passes from the package directory.
- [ ] No new test frameworks or dependencies without developer approval.

## Package-level overrides

Before applying this harness, check whether the target package defines `packages/<pkg>/AGENTS.md` or `packages/<pkg>/.agents/`. If either exists and contradicts this file, **follow the package-level instruction** (see [`README.md`](README.md#instruction-precedence)).
