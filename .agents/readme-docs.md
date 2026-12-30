---
id: readme-docs
title: Package README authoring
scope: packages/*/README.md, packages/*/README.pt.md
triggers:
  - creating or updating a package README
  - rewriting or reviewing README.md or README.pt.md
  - editing the root Ruby repository README
  - RubyGems or package documentation
  - translating README to Portuguese (README.pt.md)
---

# readme-docs

Author and maintain `README.md` files under `packages/<pkg>/` following the established br-utils-ruby conventions. Section order, badge/header templates, style rules, and reference packages are documented in [`docs/readme-docs.md`](../docs/readme-docs.md). All paths are relative to the repo root.

## Repository constraints

- English `README.md` is the source of truth; mirror every change in `README.pt.md` (faithful translation) except badges and the `## Ruby Support` section, which are English-only. `br-utils-commons` has English only.
- READMEs link to `CHANGELOG` in the footer only; do not recap changelog content.
- The `## API` errors subsection must follow [`errors.md`](errors.md) (five-part entries, summary table, rescue granularity).
- Document actual exports and defaults from source; never invent APIs.

## Before writing

1. Check for `packages/<pkg>/AGENTS.md` and `packages/<pkg>/.agents/`; apply overrides when present.
2. Read the package gemspec (`packages/<pkg>/*.gemspec`) for the gem name and description.
3. Read `src/` (and the entry-file public-API list) to list public classes, helpers, constants, and errors accurately.
4. Skim specs in `tests/` for realistic examples.
5. Identify the package archetype and follow the section order in [`docs/readme-docs.md`](../docs/readme-docs.md).
6. Check the counterpart package in the other domain (e.g. `cnpj-gen` when documenting `cpf-gen`).

## Checklist

- [ ] Archetype identified (foundation / single-purpose / aggregator)
- [ ] Gem name matches gemspec spec.name
- [ ] All public exports documented under ## API
- [ ] Ruby Support versions match required_ruby_version / CI
- [ ] Installation shows gem install / Gemfile
- [ ] Require shows require '<gem-name>'
- [ ] Quick Start shows require + realistic output
- [ ] Options table defaults match source DEFAULT_* constants
- [ ] Error docs follow [`errors.md`](errors.md) (five-part + table + granularity)
- [ ] Leaf README links present (aggregators)
- [ ] CHANGELOG footer links to ./CHANGELOG.md
- [ ] README.pt.md present (except `br-utils-commons`) and updated when README.md changes
- [ ] README.pt.md omits badges row and ## Suporte a Ruby
- [ ] Footer boilerplate unchanged

## Package-level overrides

Before applying this harness, check whether the target package defines `packages/<pkg>/AGENTS.md` or `packages/<pkg>/.agents/`. If either exists and contradicts this file, **follow the package-level instruction** (see [`README.md`](README.md#instruction-precedence)).
