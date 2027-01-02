# AGENTS.md

This file is the **primary entry point** for AI agents working in the Ruby subrepo. Read this file first. It provides baseline rules for every task and links to the specialized harnesses in [`.agents/`](.agents/) for task-specific instructions.

**Reference standard:** all packages follow a single current generation; there is no legacy/migration split. `packages/cnpj-*` and `packages/cpf-*` are symmetric modern implementations (options classes with property setters, the two-category error hierarchy, RSpec Better Specs). Use `packages/cnpj-gen` and `packages/cnpj-utilities` as canonical references for new or updated packages.

## Instruction precedence

When instructions conflict, **the more specific scope wins**:

1. **`packages/<pkg>/.agents/`**: package-level harness (if present)
2. **`packages/<pkg>/AGENTS.md`**: package-level agent rules (if present)
3. **Repository root**: [`.agents/`](.agents/) harnesses, then this file

Apply every layer relevant to your task. Where a package-level `AGENTS.md` or `.agents/` entry contradicts or overrides root-level guidance, follow the package-level instruction.

---

## Root-level guidelines

### Runtime and package manager

The project uses **Ruby** (`>= 3.1`, CI tests 3.1 through 4.0) and **Bundler**. Each package has its own `Gemfile` / `*.gemspec`, and there is no hoisted monorepo install. Install root tooling, then work per package:

```bash
bundle install                              # root: Rake, RuboCop, RSpec
cd packages/cnpj-gen && bundle install      # one package + its gemspec deps
```

Do not assume a root-level install covers package dependencies. Prefer Bundler over any other Ruby package manager.

### Dependencies

See [`.agents/dependencies.md`](.agents/dependencies.md) for the full policy (approval, RubyGems versioning, internal dep direction, `config/gems.yml` DAG).

### Project structure

The repository is a monorepo with 12 independent gems under `packages/*`. Source is shipped as installed gems; source lives under `src/` (`require_paths = ["src"]`).

```
packages/
  commons/         # Shared helpers (gem: br-utils-commons, require: br-utils-commons)
  cpf-dv/          # CPF check digits
  cpf-fmt/         # CPF formatter
  cpf-gen/         # CPF generator
  cpf-val/         # CPF validator
  cpf-utilities/   # CPF domain aggregator (module/class: CpfUtils)
  cnpj-dv/         # CNPJ check digits
  cnpj-fmt/        # CNPJ formatter
  cnpj-gen/        # CNPJ generator
  cnpj-val/        # CNPJ validator
  cnpj-utilities/  # CNPJ domain aggregator (module/class: CnpjUtils)
  br-utilities/    # Top-level CPF + CNPJ aggregator (class: BrUtils)
```

Gem names and package directories match (`cnpj-gen` → gem `cnpj-gen`, `require 'cnpj-gen'`), except the foundation package: folder `commons`, gem/require name `br-utils-commons`. Module names are CamelCase; `*-dv` becomes `*DV` (`cnpj-dv` → `CnpjDV`). Aggregator folders use `*-utilities` while commit scopes use `*-utils` (see [Commit and standards](#commit-and-standards)).

### Configurations

Shared tooling lives at the Ruby subrepo root:

- `Rakefile`: monorepo tasks (`rake lint`, `rake test`, `rake monorepo:each[test]`, …)
- `Gemfile`: root dev tooling only (Rake, RuboCop, RSpec)
- `.rubocop.yml`: shared RuboCop config (line length 120, `TargetRubyVersion: 3.1`)
- `config/gems.yml`: maps gem name to directory and internal dependencies (DAG)
- `.githooks/`: pre-commit, commit-msg, pre-push (enable with `rake hooks:install`)
- `lib/`: commit linter, release-notes extractor, shared Rake tasks
- `bin/commit-lint`, `bin/release-notes`: CLI helpers

Prefer changing these only when necessary and in line with existing patterns. Do not add per-package RuboCop config files.

### Package strategy

Packages are split by domain (`br-utils-commons`, `cpf-*`, `cnpj-*`, `br-utilities`). Follow the existing dependency direction:

```
br-utils-commons → {cpf,cnpj}-dv → {cpf,cnpj}-{gen,val}
br-utils-commons → {cpf,cnpj}-fmt
br-utils-commons → {cpf,cnpj}-utilities
br-utils-commons → br-utilities
{cpf,cnpj}-{fmt,gen,val} → {cpf,cnpj}-utilities → br-utilities
```

`{cpf,cnpj}-fmt` do **not** depend on `-dv`. Upstream packages must not require downstream ones.

### Lint and format

Linting and formatting use **RuboCop** (with `rubocop-rspec` and `rubocop-packaging`). Run from the subrepo root:

```bash
rake lint                     # check (CI equivalent)
rake format                   # auto-correct safe offenses (rubocop -a)
rake lint:autocorrect_all     # auto-correct including unsafe (rubocop -A)
```

See [`.agents/lint-config.md`](.agents/lint-config.md) for the full setup and the rule against per-package config files (human reference: [`docs/lint.md`](docs/lint.md)).

### Commit and standards

A **pure-Ruby** conventional-commits linter (`lib/commit_lint.rb`, hook in `.githooks/commit-msg`) enforces the message format. Use the **scope** (not always the folder name) when changes are isolated to one package: `<type>(<scope>): <message>` (e.g. `fix(cnpj-val): correct check digit`).

Valid scopes: `br-utils`, `cnpj-fmt`, `cnpj-dv`, `cnpj-gen`, `cnpj-val`, `cnpj-utils`, `cpf-fmt`, `cpf-dv`, `cpf-gen`, `cpf-val`, `cpf-utils`, `br-utils-commons`. Folder-to-scope exceptions: `commons` maps to `br-utils-commons`, `*-utilities` maps to `*-utils`, `br-utilities` maps to `br-utils`.

Install hooks with `rake hooks:install`. Lint a range with `rake lint:commits`.

### CI

See [`.agents/ci-release.md`](.agents/ci-release.md) for the full pipeline (matrix Ruby versions, reusable lint and test workflows, what agents must not run, local validation commands). Human reference: [`docs/ci-release.md`](docs/ci-release.md).

---

## Package-specific guidelines

### Ruby version and style

- Require `spec.required_ruby_version = '>= 3.1'` in every package gemspec.
- Add `# frozen_string_literal: true` to every Ruby file.
- Use 2-space indent; keep lines within 120 characters.

### Lint / format (DRY)

See [`.agents/lint-config.md`](.agents/lint-config.md) for the shared config, run flow, and the rule against adding per-package lint config files.

### Source layout

- Source must live under `src/`; the gemspec uses `require_paths = ["src"]`.
- The entry file is hyphenated to match the require path (`src/cnpj-gen.rb`).
- Nested files under `src/<gem-name>/` mix hyphenated require paths with snake_case implementation files.
- Specs live under `tests/` (not under `src/`).

### Errors

See [`.agents/errors.md`](.agents/errors.md) for the mandatory common hierarchy defined in `br-utils-commons` (three roots: `BrUtilsException`, `BrUtilsTypeError`, `BrUtilsArgumentError`), native superclass mapping, shared `BrUtilsCommons::Error` marker, package re-export rules, documentation shape, and checklist. Do not invent an alternate hierarchy. Human reference: [`docs/errors.md`](docs/errors.md).

### YARD

See [`.agents/yard.md`](.agents/yard.md) for conventions (class/method docs, `@raise`, `@param`, `@return`, `{Class}` links, `+code+` markup, tone). Human reference: [`docs/yard.md`](docs/yard.md).

### Commit scope

If a commit touches only one package directory (`packages/<pkg-name>/`), use that package's **scope** from [Commit and standards](#commit-and-standards) (e.g. `docs(cnpj-utils): update README` for `packages/cnpj-utilities/`).

### Changelog

See [`.agents/changelogs.md`](.agents/changelogs.md) for the full workflow (when to add an entry, SemVer bump decision, format, section headings, conciseness rules). Agents **do** edit `packages/<pkg>/CHANGELOG.md` directly; changelogs are managed manually. Do **not** bump `src/<gem>/version.rb` (`VERSION` is a `0.0.0` placeholder replaced at publish time). Human reference: [`docs/changelogs.md`](docs/changelogs.md).

### API and docs

Use [`.agents/public-api.md`](.agents/public-api.md) as the coordination checklist for any public API change (new class, method signature, option, error, or export). It links to the specialized harnesses for source, YARD, tests, README, and changelog. All README rules are in [`.agents/readme-docs.md`](.agents/readme-docs.md) (human reference: [`docs/readme-docs.md`](docs/readme-docs.md)).

### CHANGELOG.md

Edit `packages/<pkg>/CHANGELOG.md` following the rules in [`.agents/changelogs.md`](.agents/changelogs.md). Do **not** run `rake release` or `gem push`; those publish to RubyGems and are the developer's responsibility.

---

## Agent harnesses

Task-specific instructions live in [`.agents/`](.agents/). The harness catalog (IDs, files, and triggers) is [`.agents/README.md`](.agents/README.md). Read and follow the matching harness file **in full** before starting the task.

A package may define its own `packages/<pkg>/.agents/` or `packages/<pkg>/AGENTS.md`; those override conflicting root harness or README rules for that package (see [Instruction precedence](#instruction-precedence) above).

Harnesses are tool-agnostic and loaded by path, so no vendor-specific skill mapping is needed. Human-facing reference material (architecture, error hierarchy, packaging, lint, CI/release, dependency policy, and more) lives in [`docs/`](docs/), linked from the corresponding harnesses.

---

## Paths

| Purpose | Path |
|---------|------|
| Agent harnesses (catalog) | `.agents/` |
| Human-facing reference docs | `docs/` |
| Local Ruby pin | `.ruby-version` (`3.2.0`; gemspecs/CI require `>= 3.1`) |
| Shared RuboCop config | `.rubocop.yml` |
| Monorepo DAG | `config/gems.yml` |
| Root Rake entry | `Rakefile` (`rake lint`, `rake test`, `rake monorepo:each[test]`) |
| Root tooling specs | `tests/` (`commit_lint`, `release_notes`) |
| Shared Rake tasks | `lib/rake/` (`lint_tasks.rake`, `rspec_tasks.rake`, `gem_tasks.rake`, `hooks_tasks.rake`) |
| Conventional-commit linter | `lib/commit_lint.rb` / `bin/commit-lint` |
| Release-notes extractor | `lib/release_notes.rb` / `bin/release-notes` |
| Git hooks | `.githooks/` (`rake hooks:install`) |
| CI / release workflows | `.github/workflows/` |
| Root Bundler config | `Gemfile` |
| Package gemspec | `packages/*/*.gemspec` |
| Package changelogs | `packages/*/CHANGELOG.md` |
