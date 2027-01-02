![cnpj-utilities for Ruby](https://br-utils.vercel.app/img/cover_cnpj-utils.jpg)

[![Gem Version](https://img.shields.io/gem/v/cnpj-utilities)](https://rubygems.org/gems/cnpj-utilities)
[![Gem Downloads](https://img.shields.io/gem/dt/cnpj-utilities)](https://rubygems.org/gems/cnpj-utilities)
[![Ruby Version](https://img.shields.io/gem/rv/cnpj-utilities)](https://www.ruby-lang.org/)
[![Test Status](https://img.shields.io/github/actions/workflow/status/LacusSolutions/br-utils-ruby/ci.yml?label=ci/cd)](https://github.com/LacusSolutions/br-utils-ruby/actions)
[![Last Update Date](https://img.shields.io/github/last-commit/LacusSolutions/br-utils-ruby)](https://github.com/LacusSolutions/br-utils-ruby)
[![Project License](https://img.shields.io/github/license/LacusSolutions/br-utils-ruby)](https://github.com/LacusSolutions/br-utils-ruby/blob/main/LICENSE)

> 🚀 **Full support for the [new alphanumeric CNPJ format](https://github.com/user-attachments/files/23937961/calculodvcnpjalfanaumerico.pdf).**

> 🌎 [Acessar documentação em português](./README.pt.md)

A Ruby toolkit to format, generate, and validate CNPJ (Brazilian Business Tax ID). It wraps [`cnpj-fmt`](https://rubygems.org/gems/cnpj-fmt), [`cnpj-gen`](https://rubygems.org/gems/cnpj-gen), and [`cnpj-val`](https://rubygems.org/gems/cnpj-val) in a single façade class (`CnpjUtils`).

## Ruby Support

| ![Ruby 3.1](https://img.shields.io/badge/Ruby-3.1-CC342D?logo=ruby&logoColor=white) | ![Ruby 3.2](https://img.shields.io/badge/Ruby-3.2-CC342D?logo=ruby&logoColor=white) | ![Ruby 3.3](https://img.shields.io/badge/Ruby-3.3-CC342D?logo=ruby&logoColor=white) | ![Ruby 3.4](https://img.shields.io/badge/Ruby-3.4-CC342D?logo=ruby&logoColor=white) | ![Ruby 4.0](https://img.shields.io/badge/Ruby-4.0-CC342D?logo=ruby&logoColor=white) |
| --- | --- | --- | --- | --- |
| Passing ✔ | Passing ✔ | Passing ✔ | Passing ✔ | Passing ✔ |

Requires Ruby **≥ 3.1** (see `required_ruby_version` in the gemspec).

## Features

- ✅ **Unified API**: Class helpers `CnpjUtils.format` / `.generate` / `.is_valid`
- ✅ **Two-tier access**: Prefer `CnpjUtils::CnpjFormatter` / `CnpjGenerator` / `CnpjValidator` for the main classes; Options, helpers, and errors live under `CnpjUtils::CnpjFmt` / `CnpjGen` / `CnpjVal` (root siblings `CnpjFmt` / `CnpjGen` / `CnpjVal` still work)
- ✅ **Alphanumeric CNPJ**: Format, generate, and validate 14-character numeric or alphanumeric CNPJ
- ✅ **Reusable instance**: `CnpjUtils` class with optional default settings (formatter, generator, validator options or instances)
- ✅ **Flexible input**: `#format` and `#is_valid` accept a `String` or an `Array` of strings (elements concatenated in order)
- ✅ **Per-call overrides**: Instance defaults plus a per-call options `Hash`/`*Options` instance **or** keyword overrides (not both)
- ✅ **Error handling**: Component errors propagate unchanged; this gem defines `CnpjUtils::CnpjUtilsTypeMismatchError` and `CnpjUtils::CnpjUtilsInvalidArgumentCombinationException` for API misuse

## Installation

Install the gem directly:

```bash
gem install cnpj-utilities
```

Or add it to your `Gemfile` and run `bundle install`:

```ruby
gem 'cnpj-utilities'
```

This installs **`cnpj-utilities`** together with [`cnpj-fmt`](https://rubygems.org/gems/cnpj-fmt), [`cnpj-gen`](https://rubygems.org/gems/cnpj-gen), and [`cnpj-val`](https://rubygems.org/gems/cnpj-val). You do **not** need separate `gem install` / `gem` lines for the component packages when using **`cnpj-utilities`**.

## Require

```ruby
require 'cnpj-utilities'
```

## Quick Start

Basic usage with class helpers (aliases of `CnpjUtils::DEFAULT`):

```ruby
require 'cnpj-utilities'

cnpj = '03603568000195'

CnpjUtils.format(cnpj)                 # => "03.603.568/0001-95"
CnpjUtils.format(cnpj, hidden: true)   # => "03.603.***/****-**"
CnpjUtils.format(                      # => "03603568|0001_95"
  cnpj,
  dot_key: '',
  slash_key: '|',
  dash_key: '_'
)

CnpjUtils.generate                       # => e.g. "AB123CDE000155" (14-char alphanumeric)
CnpjUtils.generate(format: true)         # => e.g. "AB.123.CDE/0001-55"
CnpjUtils.generate(prefix: '45623767')   # => e.g. "45623767000296"
CnpjUtils.generate(type: 'numeric')      # => e.g. "65453043000178" (digits only)

CnpjUtils.is_valid('98765432000198')       # => true
CnpjUtils.is_valid('98.765.432/0001-98')   # => true
CnpjUtils.is_valid('1QB5UKALPYFP59')       # => true (alphanumeric)
CnpjUtils.is_valid('98765432000199')       # => false
```

## Usage

You can work in these equivalent ways:

1. **`CnpjUtils.format` / `.generate` / `.is_valid`** — class helpers for quick one-off calls (forward to `DEFAULT`).
2. **`CnpjUtils::DEFAULT`** — mutable shared singleton (same object the class helpers use; process-wide / not thread-isolated).
3. **`CnpjUtils.new`** — configurable instance with shared defaults across format, generate, and validate.
4. **Main classes under `CnpjUtils`** — `CnpjUtils::CnpjFormatter`, `CnpjUtils::CnpjGenerator`, `CnpjUtils::CnpjValidator`.
5. **Nested package modules** — Options, helpers, errors, and types via `CnpjUtils::CnpjFmt` / `CnpjGen` / `CnpjVal` (e.g. `CnpjUtils::CnpjFmt::CnpjFormatterOptions`, `CnpjUtils::CnpjFmt.cnpj_fmt`).
6. **Root sibling modules** (still supported) — `CnpjFmt`, `CnpjGen`, `CnpjVal` unchanged.

All approaches expose the same options and behavior. For exhaustive option tables and component-specific details, see the README of each [bundled package](#bundled-packages).

### Formatter options

When calling `#format(cnpj_input, options = nil, **keywords)`, all options are optional:

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `hidden` | `Boolean` | `false` | When `true`, mask characters in `hidden_start`–`hidden_end` with `hidden_key` |
| `hidden_key` | `String` | `'*'` | Character(s) used to replace masked characters |
| `hidden_start` | `Integer` | `5` | Start index (0–13, inclusive) of the range to hide |
| `hidden_end` | `Integer` | `13` | End index (0–13, inclusive) of the range to hide |
| `dot_key` | `String` | `'.'` | Dot delimiter (e.g. in `12.345.678`) |
| `slash_key` | `String` | `'/'` | Slash delimiter (e.g. before branch `…/0001-90`) |
| `dash_key` | `String` | `'-'` | Dash delimiter (e.g. before check digits `…-90`) |
| `escape` | `Boolean` | `false` | When `true`, escape HTML special characters in the result |
| `encode` | `Boolean` | `false` | When `true`, URL-encode the result (similar to JavaScript `encodeURIComponent`) |
| `on_fail` | `Proc` / callable | returns `''` | Callback when sanitized input length ≠ 14; return value is used as result |

### Generator options

When calling `#generate(options = nil, **keywords)`, all options are optional:

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `format` | `Boolean` | `false` | When `true`, return the generated CNPJ in standard format (`00.000.000/0000-00`) |
| `prefix` | `String` | `''` | Partial start string (0–12 alphanumeric chars). Missing characters are generated and check digits computed. |
| `type` | `String` | `'alphanumeric'` | Character set for the randomly generated part: `'numeric'`, `'alphabetic'`, or `'alphanumeric'`. **Check digits are always numeric.** |

Prefix rules: base ID (first 8 chars) and branch ID (chars 9–12) cannot be all zeros; 12 repeated digits (e.g. `111111111111`) are also not allowed.

### Validator options

When calling `#is_valid(cnpj_input, options = nil, **keywords)`, all options are optional:

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `case_sensitive` | `Boolean` | `true` | When `false`, lowercase letters are accepted for alphanumeric CNPJ (input is uppercased before validation). |
| `type` | `String` | `'alphanumeric'` | `'numeric'`: only digits (0–9); `'alphanumeric'`: digits and letters (0–9, A–Z). |

### Class helpers (`CnpjUtils.format` / `.generate` / `.is_valid`)

These class methods are aliases of the same methods on `CnpjUtils::DEFAULT`. Prefer them for one-off calls:

```ruby
CnpjUtils.format('03603568000195')
CnpjUtils.generate(type: 'numeric')
CnpjUtils.is_valid('98765432000198')
```

### `CnpjUtils::DEFAULT` (default instance)

`CnpjUtils::DEFAULT` is the pre-built, **mutable** singleton behind the class helpers (parity with the JS default export / Python `cnpj_utils`). Its configuration is **process-wide and shared across threads**: mutating it (e.g. `DEFAULT.formatter = …`) affects subsequent `CnpjUtils.format` / `.generate` / `.is_valid` calls for every caller in the process. Prefer `CnpjUtils.new` or per-call options for concurrent or isolated work; custom instances stay independent of `DEFAULT`:

```ruby
CnpjUtils::DEFAULT.formatter = { slash_key: '|' }
CnpjUtils.format('01ABC234000X56')   # => "01.ABC.234|000X-56"

custom = CnpjUtils.new
custom.format('01ABC234000X56')      # => "01.ABC.234/000X-56" (unaffected)
```

Instance methods on `DEFAULT` (and any `CnpjUtils` instance):

- **`#format(cnpj_input, options = nil, **keywords)`**: Formats a CNPJ string or array of strings. Delegates to the internal formatter. Input must be 14 alphanumeric characters (after sanitization); otherwise `on_fail` is used.
- **`#generate(options = nil, **keywords)`**: Generates a valid CNPJ. Delegates to the internal generator.
- **`#is_valid(cnpj_input, options = nil, **keywords)`**: Returns `true` if the CNPJ is valid. Delegates to the internal validator.

### `CnpjUtils` (class)

For custom default formatter, generator, or validator, create your own instance:

```ruby
require 'cnpj-utilities'

utils = CnpjUtils.new(
  formatter: { hidden: true, hidden_key: '#' },
  generator: { type: 'numeric', format: true },
  validator: { type: 'numeric', case_sensitive: false }
)

utils.format('RK0CMT3W000100')         # => "RK.0CM.###/####-##"
utils.generate                         # => e.g. "73.008.535/0005-06"
utils.is_valid('98.765.432/0001-98')   # => true

# Access or replace internal instances
utils.formatter   # => CnpjFmt::CnpjFormatter
utils.generator   # => CnpjGen::CnpjGenerator
utils.validator   # => CnpjVal::CnpjValidator
```

- **`CnpjUtils.new(settings = nil, **keywords)`**: Optional settings. Pass either a settings `Hash` with `:formatter`, `:generator`, and/or `:validator` keys, **or** the same keys as keyword arguments — not both (passing both raises `CnpjUtils::CnpjUtilsInvalidArgumentCombinationException`). Each value may be a component instance, a `*Options` instance (stored by reference — mutating it later affects subsequent calls with no per-call override), a plain options `Hash`, or omitted/`nil` for defaults.
- **`#format(cnpj_input, options = nil, **keywords)`**: Same as the default instance; per-call options override the formatter’s defaults for that call only. Pass either an options `Hash`/`CnpjFmt::CnpjFormatterOptions` **or** keyword overrides — not both.
- **`#generate(options = nil, **keywords)`**: Same as the default instance; per-call options override the generator’s defaults. Pass either an options `Hash`/`CnpjGen::CnpjGeneratorOptions` **or** keyword overrides — not both.
- **`#is_valid(cnpj_input, options = nil, **keywords)`**: Same as the default instance; per-call options override the validator’s defaults. Pass either an options `Hash`/`CnpjVal::CnpjValidatorOptions` **or** keyword overrides — not both.
- **`#formatter`**, **`#generator`**, **`#validator`**: Accessors (getters and setters) for the internal components. Setters accept the same shapes as the constructor. To change a single option without replacing the instance, mutate the component’s options (e.g. `utils.formatter.options.hidden = true`).

Instance defaults and per-call overrides:

```ruby
require 'cnpj-utilities'

utils = CnpjUtils.new(
  formatter: { hidden: true, hidden_key: '#' },
  generator: { format: true },
  validator: { type: 'numeric' }
)

cnpj = '03603568000195'

utils.format(cnpj)                  # masked (instance formatter defaults)
utils.format(cnpj, hidden: false)   # this call only: unmasked
utils.generate(format: false)       # this call only: compact output
utils.is_valid('1QB5UKALPYFP59')    # => false (instance validator is numeric-only)
utils.is_valid(                     # => true for this call
  '1QB5UKALPYFP59',
  type: 'alphanumeric'
)
```

Options can also be passed as a `Hash` (or options instance) on each method — without keyword overrides:

```ruby
utils.format(cnpj, { slash_key: '|' })
utils.generate({ prefix: '12345', type: 'numeric' })
utils.is_valid('1QB5UKALPYFP59', { case_sensitive: false })
```

### Using component classes and nested modules

Preferred paths after `require 'cnpj-utilities'`:

```ruby
require 'cnpj-utilities'

# Main classes at the façade root
formatter = CnpjUtils::CnpjFormatter.new(hidden: true)
generator = CnpjUtils::CnpjGenerator.new(type: 'numeric')
validator = CnpjUtils::CnpjValidator.new

formatter.format('AB123XYZ000123')   # => "AB.123.***/****-**"

# Options, helpers, and errors under nested package modules
options = CnpjUtils::CnpjFmt::CnpjFormatterOptions.new(slash_key: '|')
CnpjUtils::CnpjFmt.cnpj_fmt('03603568000195')   # => "03.603.568/0001-95"

begin
  CnpjUtils::CnpjFmt.cnpj_fmt(12_345)
rescue CnpjUtils::CnpjFmt::CnpjFormatterInputTypeError
  # wrong input type
end
```

Root siblings remain supported (same objects as the nests):

```ruby
CnpjFmt.cnpj_fmt('01ABC234000X56', slash_key: '|')   # => "01.ABC.234|000X-56"
CnpjGen.cnpj_gen(type: 'numeric')                    # => e.g. "65453043000178"
CnpjVal.cnpj_val('9JN7MGLJZXIO50')                   # => true
CnpjFmt::CnpjFormatter.new(hidden: true)
```

See [`cnpj-fmt`](../cnpj-fmt/README.md), [`cnpj-gen`](../cnpj-gen/README.md), and [`cnpj-val`](../cnpj-val/README.md) for full option and error details.

## API

### Exports

After `require 'cnpj-utilities'`:

- **`CnpjUtils`**: Façade class to create a utils instance with optional default formatter, generator, and validator settings.
- **`CnpjUtils.format` / `.generate` / `.is_valid`**: Class helpers that forward to `CnpjUtils::DEFAULT`.
- **`CnpjUtils::DEFAULT`**: Mutable pre-built `CnpjUtils` instance (same object the class helpers use). Process-wide / shared across threads — prefer `CnpjUtils.new` or per-call options under concurrency.
- **`CnpjUtils::VERSION`**: Gem version string.
- **Main-class shortcuts**: `CnpjUtils::CnpjFormatter`, `CnpjUtils::CnpjGenerator`, `CnpjUtils::CnpjValidator` (same objects as the sibling classes).
- **Nested package modules**: `CnpjUtils::CnpjFmt`, `CnpjUtils::CnpjGen`, `CnpjUtils::CnpjVal` — full sibling surface (Options, helpers, errors, types). Options/helpers/errors are **not** aliased at the `CnpjUtils` root.
- **Root sibling modules** (still supported): `CnpjFmt`, `CnpjGen`, `CnpjVal` — same objects as the nests.

### Errors & Exceptions

`CnpjUtils` defines only API-misuse errors for this gem’s argument rules. Component errors are raised by the bundled packages and propagate unchanged; all custom errors include the shared `BrUtilsCommons::Error` marker module.

Errors share the common BR Utils hierarchy: type errors descend from `BrUtilsCommons::BrUtilsTypeError` (`TypeError`), argument-combination errors descend from `BrUtilsCommons::BrUtilsArgumentError` (`ArgumentError`), and domain errors descend from `BrUtilsCommons::BrUtilsException` (`RangeError`). `rescue BrUtilsCommons::Error` catches every custom error across all BR Utils packages.

This gem defines **no** domain errors of its own — domain failures come only from the [bundled packages](#propagated-from-bundled-packages) and keep those packages’ namespaces. Formatting length failure is delivered to `on_fail` (not raised); invalid document data on `#is_valid` returns `false`.

Errors defined by this gem are **API misuse** only (wrong type or invalid argument combination). They live in `BrUtilsCommons` and are re-exported under the `CnpjUtils` namespace as the same class objects, alongside the root/base aliases `CnpjUtils::CnpjUtilsException` and `CnpjUtils::CnpjUtilsTypeError`. The settings type-mismatch leaf preserves the legacy `"CnpjUtils settings must be a Hash. Got <Class>."` wording. This gem defines **no** domain leaves of its own.

##### Summary

| Class | Inherits from | Category | Trigger condition |
|---|---|---|---|
| `CnpjUtils::CnpjUtilsInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (+ `include BrUtilsCommons::Error`) | API misuse | Raised when `CnpjUtils.new`, `#format`, `#generate`, `#is_valid`, or the class helpers receive both a non-`nil` settings/options Hash (or options instance) and any non-`nil` keyword argument. |
| `CnpjUtils::CnpjUtilsTypeMismatchError` | `CnpjUtils::CnpjUtilsTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | API misuse | Raised when `CnpjUtils.new` receives a non-`nil` `settings` argument that is not a `Hash`. |

##### `BrUtilsCommons::Error` (marker module)

- **Inheritance:** module marker mixed into every library error via `include` (not a class).
- **Category:** N/A (rescue target only) — not a failure mode by itself.
- **When it is raised:** Never raised directly; included by every custom error the library raises or constructs for `on_fail`.
- **Example:** N/A
- **How to rescue it:**

```ruby
rescue BrUtilsCommons::Error
  # every custom error from any BR Utils package
```

##### `CnpjUtils::CnpjUtilsException`

- **Inheritance:** `CnpjUtils::CnpjUtilsException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error — namespace alias for the shared CNPJ domain root; this gem defines no domain leaves of its own.
- **When it is raised:** Not raised by this gem directly; domain failures from the bundled CNPJ packages descend from this alias.
- **Example:** Prefer a bundled component leaf such as `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException`.
- **How to rescue it:**

```ruby
rescue CnpjUtils::CnpjUtilsException
  # every domain failure from the bundled CNPJ packages
```

##### `CnpjUtils::CnpjUtilsTypeError`

- **Inheritance:** `CnpjUtils::CnpjUtilsTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — ancestor for type-contract violations.
- **When it is raised:** Not raised directly; prefer raising a leaf subclass.
- **Example:** Prefer `CnpjUtils::CnpjUtilsTypeError` leaf subclasses over raising `CnpjUtils::CnpjUtilsTypeError` directly.
- **How to rescue it:**

```ruby
rescue CnpjUtils::CnpjUtilsTypeError
  # every type-contract violation in this package
```

##### `BrUtilsCommons::BrUtilsArgumentError`

- **Inheritance:** `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — shared ancestor for every invalid argument-combination error across BR Utils packages.
- **When it is raised:** Not raised directly; prefer raising a concrete `*InvalidArgumentCombinationException` leaf.
- **Example:** Prefer a concrete leaf over raising `BrUtilsCommons::BrUtilsArgumentError` directly.
- **How to rescue it:**

```ruby
rescue BrUtilsCommons::BrUtilsArgumentError
  # every invalid argument-combination error across BR Utils packages
```

##### `CnpjUtils::CnpjUtilsInvalidArgumentCombinationException`

- **Inheritance:** `CnpjUtils::CnpjUtilsInvalidArgumentCombinationException < BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — the caller mixed mutually exclusive argument patterns.
- **When it is raised:** Raised when `CnpjUtils.new`, `#format`, `#generate`, `#is_valid`, or the class helpers receive both a non-`nil` settings/options Hash (or options instance) and any non-`nil` keyword argument.
- **Example:**

```ruby
CnpjUtils.new({ formatter: {} }, generator: CnpjGen::CnpjGenerator.new)
# raises CnpjUtils::CnpjUtilsInvalidArgumentCombinationException
```

- **How to rescue it:**

```ruby
rescue CnpjUtils::CnpjUtilsInvalidArgumentCombinationException
  # this exact failure mode

rescue BrUtilsCommons::BrUtilsArgumentError
  # broader ancestor covering this family
```

##### `CnpjUtils::CnpjUtilsTypeMismatchError`

- **Inheritance:** `CnpjUtils::CnpjUtilsTypeMismatchError < CnpjUtils::CnpjUtilsTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — the caller passed a value of the wrong type.
- **When it is raised:** Raised when `CnpjUtils.new` receives a non-`nil` `settings` argument that is not a `Hash`.
- **Example:**

```ruby
CnpjUtils.new('not-a-hash')   # raises CnpjUtils::CnpjUtilsTypeMismatchError
CnpjUtils.new(false)          # raises CnpjUtils::CnpjUtilsTypeMismatchError
```

- **How to rescue it:**

```ruby
rescue CnpjUtils::CnpjUtilsTypeMismatchError
  # this exact failure mode

rescue CnpjUtils::CnpjUtilsTypeError
  # broader ancestor covering this family
```

##### Rescue granularity

Each level is shown as its own standalone example (do not merge them into one `rescue` ladder — a broad native handler would make narrower clauses unreachable).

```ruby
require 'cnpj-utilities'

# 1) Native class — catches misuse errors of that type kind, including non-library ones.
begin
  CnpjUtils.new('not-a-hash')
rescue TypeError
  # `CnpjUtils::CnpjUtilsTypeMismatchError` and any other TypeError (library or not)
end
```

```ruby
require 'cnpj-utilities'

# 1) Native class — catches misuse errors of that kind, including non-library ones.
begin
  CnpjUtils.new({ formatter: {} }, generator: CnpjGen::CnpjGenerator.new)
rescue ArgumentError
  # `CnpjUtils::CnpjUtilsInvalidArgumentCombinationException` and any other ArgumentError (library or not)
end
```

```ruby
require 'cnpj-utilities'

# 2) Package domain ancestor — this package defines no domain leaves.
# Domain failures from other BR Utils packages are caught through
# BrUtilsCommons::BrUtilsException.
begin
  CnpjUtils.new({ formatter: {} }, generator: CnpjGen::CnpjGenerator.new)
rescue BrUtilsCommons::BrUtilsException
  # domain failures from other BR Utils packages (not raised by this package)
end
```

```ruby
require 'cnpj-utilities'

# 3) BrUtilsCommons::Error — catches everything any BR Utils package raises, regardless of native ancestry.
begin
  CnpjUtils.new({ formatter: {} }, generator: CnpjGen::CnpjGenerator.new)
rescue BrUtilsCommons::Error
  # every custom error that includes BrUtilsCommons::Error
end
```

```ruby
require 'cnpj-utilities'

# 4) Specific leaf class — catches only that exact failure mode.
begin
  CnpjUtils.new({ formatter: {} }, generator: CnpjGen::CnpjGenerator.new)
rescue CnpjUtils::CnpjUtilsInvalidArgumentCombinationException
  # only CnpjUtils::CnpjUtilsInvalidArgumentCombinationException
end
```

##### Notable attributes

Structured attributes on raised or constructed errors:

- `CnpjUtils::CnpjUtilsTypeMismatchError`: `actual_input`, `actual_type`, `expected_type`

##### Propagated from bundled packages

Component errors keep their package namespaces and propagate unchanged through the façade (and via nested / root sibling APIs). Every custom error includes `BrUtilsCommons::Error` for library-wide rescue. Invalid CPF/CNPJ data on `#is_valid` returns `false` (no domain raise). Formatting length failure is **not** raised by `#format` — it is delivered to **`on_fail`** as the package input-length exception (default `on_fail` returns `''`).

The table below lists the propagated classes; see each bundled package README for full five-part entries and examples.

| Class | Inherits from | Category | Trigger condition |
|---|---|---|---|
| `CnpjFmt::CnpjFormatterInputTypeError` | `CnpjFmt::CnpjFormatterTypeError < TypeError` | API misuse | Raised when the CNPJ input is not a `String` or an `Array` of strings. |
| `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` | API misuse | Raised when CnpjFmt formatter entry points receive both an options instance/Hash and any non-`nil` keyword argument. |
| `CnpjFmt::CnpjFormatterOptionsTypeError` | `CnpjFmt::CnpjFormatterTypeError < TypeError` | API misuse | Raised when a CNPJ formatting option or the `on_fail` callback result has an invalid type. |
| `CnpjFmt::CnpjFormatterInputLengthException` | `CnpjFmt::CnpjFormatterException < RangeError` | Domain error | Constructed (not raised) when the sanitized CNPJ input does not contain exactly 14 characters, then passed to `on_fail`. |
| `CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException` | `CnpjFmt::CnpjFormatterException < RangeError` | Domain error | Raised when a CNPJ formatting key option contains a disallowed character. |
| `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException` | `CnpjFmt::CnpjFormatterException < RangeError` | Domain error | Raised when `hidden_start` or `hidden_end` falls outside the valid `0`–`13` index range for CNPJ formatting. |
| `CnpjGen::CnpjGeneratorInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` | API misuse | Raised when generator entry points receive both an options instance/Hash and any non-`nil` keyword argument. |
| `CnpjGen::CnpjGeneratorOptionsTypeError` | `CnpjGen::CnpjGeneratorTypeError < TypeError` | API misuse | Raised when a CNPJ generator option has an invalid type. |
| `CnpjGen::CnpjGeneratorOptionPrefixInvalidException` | `CnpjGen::CnpjGeneratorException < RangeError` | Domain error | Raised when `prefix` is ineligible (zeroed base ID, zeroed branch ID, or 12 repeated digits). |
| `CnpjGen::CnpjGeneratorOptionTypeInvalidException` | `CnpjGen::CnpjGeneratorException < RangeError` | Domain error | Raised when `type` is not one of the allowed values (`alphabetic`, `alphanumeric`, `numeric`). |
| `CnpjVal::CnpjValidatorInputTypeError` | `CnpjVal::CnpjValidatorTypeError < TypeError` | API misuse | Raised when the CNPJ input is not a `String` or an `Array` of strings. |
| `CnpjVal::CnpjValidatorInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` | API misuse | Raised when validator entry points receive both an options instance/Hash and any non-`nil` keyword argument. |
| `CnpjVal::CnpjValidatorOptionsTypeError` | `CnpjVal::CnpjValidatorTypeError < TypeError` | API misuse | Raised when a CNPJ validator option has an invalid type. |
| `CnpjVal::CnpjValidatorOptionTypeInvalidException` | `CnpjVal::CnpjValidatorException < RangeError` | Domain error | Raised when `type` is not one of the allowed values (`alphanumeric`, `numeric`). |

Bundled package references: [`cnpj-fmt`](../cnpj-fmt/README.md), [`cnpj-gen`](../cnpj-gen/README.md), [`cnpj-val`](../cnpj-val/README.md).

### Bundled packages

| Package | Main resources | README |
|---------|----------------|--------|
| [`cnpj-fmt`](https://rubygems.org/gems/cnpj-fmt) | `CnpjFmt::CnpjFormatter`, `CnpjFmt::CnpjFormatterOptions`, `CnpjFmt.cnpj_fmt` | [docs](../cnpj-fmt/README.md) |
| [`cnpj-gen`](https://rubygems.org/gems/cnpj-gen) | `CnpjGen::CnpjGenerator`, `CnpjGen::CnpjGeneratorOptions`, `CnpjGen.cnpj_gen` | [docs](../cnpj-gen/README.md) |
| [`cnpj-val`](https://rubygems.org/gems/cnpj-val) | `CnpjVal::CnpjValidator`, `CnpjVal::CnpjValidatorOptions`, `CnpjVal.cnpj_val` | [docs](../cnpj-val/README.md) |

All of the above are pulled in as dependencies of **`cnpj-utilities`**. For exhaustive option tables, exception lists, and edge-case behavior, see each package README.

## Contribution & Support

We welcome contributions! Please see our [Contributing Guidelines](https://github.com/LacusSolutions/br-utils-ruby/blob/main/CONTRIBUTING.md) for details. If you find this project helpful, please consider:

- ⭐ Starring the repository
- 🤝 Contributing to the codebase
- 💡 [Suggesting new features](https://github.com/LacusSolutions/br-utils-ruby/issues)
- 🐛 [Reporting bugs](https://github.com/LacusSolutions/br-utils-ruby/issues)

## License

This project is licensed under the MIT License — see the [LICENSE](https://github.com/LacusSolutions/br-utils-ruby/blob/main/LICENSE) file for details.

## Changelog

See [CHANGELOG](./CHANGELOG.md) for a list of changes and version history.

---

Made with ❤️ by [Lacus Solutions](https://github.com/LacusSolutions)
