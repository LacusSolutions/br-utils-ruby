---
id: changelogs
title: Changelog entries
scope: packages/*/CHANGELOG.md
triggers:
  - creating or editing a CHANGELOG.md entry
  - deciding whether a change needs a changelog entry
  - choosing a SemVer bump level
  - reviewing changelog entries before release
---

# changelogs

Maintain `packages/<pkg>/CHANGELOG.md` files following the workflow, SemVer rules, format, and conciseness rules in [`docs/changelogs.md`](../docs/changelogs.md). All `git tag` and SemVer lookups must run from inside the Ruby subrepo (`cd ruby/`); the workspace root is not a Git repo.

> The workspace-level rule at [`../../.agents/rules/ruby/changelog-package.md`](../../.agents/rules/ruby/changelog-package.md) owns the canonical changelog-authoring rules for Ruby packages; keep this harness consistent with it.

## Repository constraints

- `packages/<pkg>/CHANGELOG.md` files are the **only** files agents create or edit in this workflow.
- Do **not** run `rake release`, `gem push`, create GitHub Releases, or push git tags. Only the developer does that.
- Do **not** edit released sections; once tagged, history is immutable.
- Do **not** edit the top-level `# <pkg>` heading.
- Do **not** bump `packages/<pkg>/src/<gem>/version.rb`; `VERSION` is a `0.0.0` placeholder replaced at publish time.
- Skip dev-only changes (tests, CI, lint config, dev deps, repo hygiene); see [`docs/changelogs.md`](../docs/changelogs.md#step-3-skip-dev-only-changes).

## Agent checklist

- [ ] Latest stable tag determined with the tag lookup from [`docs/changelogs.md`](../docs/changelogs.md#step-1-determine-the-latest-released-version)
- [ ] Entry skipped if every change is dev-only
- [ ] New section prepended, or in-progress section refined/promoted
- [ ] SemVer level matches the cumulative user-facing changes
- [ ] Section heading, bullet format, and conciseness rules followed (≤ 8 bullets per version)
- [ ] Released sections and `# <pkg>` heading untouched
- [ ] `version.rb` untouched

## Package-level overrides

Before applying this harness, check whether the target package defines `packages/<pkg>/AGENTS.md` or `packages/<pkg>/.agents/`. If either exists and contradicts this file on the same topic, **follow the package-level instruction** (see [`README.md`](README.md#instruction-precedence)).

## Reference

| Concern | Path |
|---------|------|
| Full changelog workflow | [`docs/changelogs.md`](../docs/changelogs.md) |
| Workspace rule | [`../../.agents/rules/ruby/changelog-package.md`](../../.agents/rules/ruby/changelog-package.md) |
| Format reference | `packages/cnpj-gen/CHANGELOG.md` |
| Aggregator format reference | `packages/br-utilities/CHANGELOG.md` |
| Tag lookup | `cd ruby && git tag -l '<gem-name>@*' \| sort -V` |
