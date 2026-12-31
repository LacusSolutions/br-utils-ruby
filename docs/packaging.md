# Packaging, build, and publish

Ruby packages **do** have a build step (`gem build` via `rake build`). The build is fully driven by `lib/rake/gem_tasks.rake`; do not hand-roll a different layout or invoke `gem build` with ad-hoc flags unless you are debugging.

## Repository conventions

- Every package has one hyphenated `*.gemspec` named after the gem next to a `src/` layout (`require_paths = ["src"]`); the foundation gemspec is `packages/commons/br-utils-commons.gemspec`.
- `<Pkg>::VERSION` is a **placeholder** (`'0.0.0'`) in `src/<gem>/version.rb`. The real version is written in at publish time by the release workflow. Do **not** bump `version.rb`.
- Publishing to RubyGems is the developer's responsibility (`rake release` / `gem push`); contributors do not run it. See [ci-release.md](./ci-release.md).
- Do not commit build artifacts (`*.gem`, `pkg/`). They are ignored.

## Gemspec anatomy

Copy the shape from `packages/cnpj-gen/cnpj-gen.gemspec`. Required fields:

```ruby
# frozen_string_literal: true

require_relative 'src/cnpj-gen/version'

Gem::Specification.new do |spec|
  spec.name          = 'cnpj-gen'          # equals the folder name (except foundation: commons -> br-utils-commons)
  spec.version       = CnpjGen::VERSION
  spec.authors       = ['Julio L. Muller']
  spec.email         = ['juliolmuller@outlook.com']
  spec.summary       = '...'
  spec.description   = '...'
  spec.homepage      = 'https://github.com/LacusSolutions/br-utils-ruby'
  spec.license       = 'MIT'
  spec.required_ruby_version = '>= 3.1'
  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['rubygems_mfa_required'] = 'true'
  spec.files         = Dir['src/**/*'] + ['LICENSE', 'README.md', 'README.pt.md', 'CHANGELOG.md']
  spec.require_paths = ['src']
  spec.add_dependency 'cnpj-dv', '>= 2.0.0', '< 2.1.0'
  spec.add_dependency 'br-utils-commons', '>= 1.0.0', '< 2.0.0'
end
```

Foundation (`br-utils-commons`) omits `README.pt.md` from `spec.files`. Do not use `path:` in the gemspec.

### Public-API-relevant keys

Changes to `spec.name`, `required_ruby_version`, or runtime `add_dependency` are **public API**; see [public-api.md](./public-api.md) and add a CHANGELOG entry. Changes to `add_development_dependency`, metadata test flags, or file lists that do not drop `src/` are dev-only.

### Version file

```ruby
# frozen_string_literal: true

module CnpjGen
  VERSION = '0.0.0'
end
```

Leave `VERSION` as `'0.0.0'`. Propose the next SemVer only in `CHANGELOG.md`.

## Build / clean commands

From a package directory (`packages/<pkg>/`):

```bash
bundle exec rake build        # gem build → <gem>-<version>.gem (after clean)
bundle exec rake gem:clean    # remove *.gem and pkg/
```

The package `Rakefile` loads `lib/rake/gem_tasks.rake` and `lib/rake/rspec_tasks.rake`. Do not duplicate those tasks.

Root `rake release` (used by the release-gem action) requires `RELEASE_PACKAGE=<dir>` and runs that package's `rake release` (build + `gem push`). Contributors do not run it.

## Publish (maintainer only)

The release workflow overwrites `VERSION` in place, then publishes via `rubygems/release-gem` with OIDC trusted publishing. See [ci-release.md](./ci-release.md).

Preview notes locally:

```bash
ruby bin/release-notes cnpj-gen              # latest CHANGELOG section
ruby bin/release-notes cnpj-gen --version 1.0.0
```

## Reference

| Concern | Path |
|---------|------|
| Canonical leaf gemspec | `packages/cnpj-gen/cnpj-gen.gemspec` |
| Foundation gemspec | `packages/commons/br-utils-commons.gemspec` |
| Shared gem tasks | `lib/rake/gem_tasks.rake` |
| Release-notes CLI | `bin/release-notes` |
