![cnpj-fmt for Ruby](https://br-utils.vercel.app/img/cover_cnpj-fmt.jpg)

[![Gem Version](https://img.shields.io/gem/v/cnpj-fmt)](https://rubygems.org/gems/cnpj-fmt)
[![Gem Downloads](https://img.shields.io/gem/dt/cnpj-fmt)](https://rubygems.org/gems/cnpj-fmt)
[![Ruby Version](https://img.shields.io/gem/rv/cnpj-fmt)](https://www.ruby-lang.org/)
[![Test Status](https://img.shields.io/github/actions/workflow/status/LacusSolutions/br-utils-ruby/ci.yml?label=ci/cd)](https://github.com/LacusSolutions/br-utils-ruby/actions)
[![Last Update Date](https://img.shields.io/github/last-commit/LacusSolutions/br-utils-ruby)](https://github.com/LacusSolutions/br-utils-ruby)
[![Project License](https://img.shields.io/github/license/LacusSolutions/br-utils-ruby)](https://github.com/LacusSolutions/br-utils-ruby/blob/main/LICENSE)

> 🚀 **Full support for the [new alphanumeric CNPJ format](https://github.com/user-attachments/files/23937961/calculodvcnpjalfanaumerico.pdf).**

> 🌎 [Acessar documentação em português](./README.pt.md)

A Ruby utility to format CNPJ (Brazilian Business Tax ID).

## Ruby Support

| ![Ruby 3.1](https://img.shields.io/badge/Ruby-3.1-CC342D?logo=ruby&logoColor=white) | ![Ruby 3.2](https://img.shields.io/badge/Ruby-3.2-CC342D?logo=ruby&logoColor=white) | ![Ruby 3.3](https://img.shields.io/badge/Ruby-3.3-CC342D?logo=ruby&logoColor=white) | ![Ruby 3.4](https://img.shields.io/badge/Ruby-3.4-CC342D?logo=ruby&logoColor=white) | ![Ruby 4.0](https://img.shields.io/badge/Ruby-4.0-CC342D?logo=ruby&logoColor=white) |
| --- | --- | --- | --- | --- |
| Passing ✔ | Passing ✔ | Passing ✔ | Passing ✔ | Passing ✔ |

## Features

- ✅ **Alphanumeric CNPJ**: Supports 14-character alphanumeric CNPJ (digits and letters, e.g. `RK0CMT3W000100`)
- ✅ **Flexible input**: Accepts `String` or `Array` of strings; array elements are concatenated in order
- ✅ **Format agnostic**: Strips non-alphanumeric characters and uppercases letters before formatting
- ✅ **Custom delimiters**: `dot_key`, `slash_key`, and `dash_key` may be empty, single-, or multi-character strings
- ✅ **Masking**: Optional hiding of a character range with a configurable replacement string (`hidden`, `hidden_key`, `hidden_start`, `hidden_end`)
- ✅ **HTML & URL output**: Optional `escape` (HTML entities) and `encode` (URI component encoding, similar to JavaScript `encodeURIComponent`)
- ✅ **Length errors without throwing**: Invalid length after sanitization is handled via `on_fail` (default returns an empty string)
- ✅ **Minimal dependencies**: Only [`br-utils-commons`](https://rubygems.org/gems/br-utils-commons)
- ✅ **Error handling**: API misuse vs domain errors with a `BrUtilsCommons::Error` marker for library-wide rescue

## Installation

Install the gem directly:

```bash
gem install cnpj-fmt
```

Or add it to your `Gemfile` and run `bundle install`:

```ruby
gem 'cnpj-fmt'
```

## Require

```ruby
require 'cnpj-fmt'
```

## Quick Start

```ruby
require 'cnpj-fmt'

formatter = CnpjFmt::CnpjFormatter.new

formatter.format('03603568000195')   # => "03.603.568/0001-95"
formatter.format('12ABC34500DE99')   # => "12.ABC.345/00DE-99"
formatter.format('RK0CMT3W000100')   # => "RK.0CM.T3W/0001-00"
```

Basic helper usage:

```ruby
require 'cnpj-fmt'

cnpj = '03603568000195'

CnpjFmt.cnpj_fmt(cnpj)                 # => "03.603.568/0001-95"
CnpjFmt.cnpj_fmt(cnpj, hidden: true)   # => "03.603.***/****-**"
CnpjFmt.cnpj_fmt(                      # => "03603568|0001_95"
  cnpj,
  dot_key: '',
  slash_key: '|',
  dash_key: '_'
)
```

## Usage

The main entry points are the class `CnpjFmt::CnpjFormatter`, the options class `CnpjFmt::CnpjFormatterOptions`, and the helper `CnpjFmt.cnpj_fmt`.

### `CnpjFmt::CnpjFormatter`

- **`initialize(options = nil, **keywords)`**: Optional default formatting options. When `options` is given (a `CnpjFmt::CnpjFormatterOptions` instance or a `Hash`) alone, it determines the default options; a `CnpjFmt::CnpjFormatterOptions` instance is stored by reference (mutating it later affects future `format` calls that do not pass per-call options), while a `Hash` builds a new instance. When `options` is omitted (`nil`), the default options are built exclusively from the keyword arguments (`hidden:`, `hidden_key:`, `dot_key:`, …). Passing `options` together with any non-`nil` keyword raises `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException` instead of silently ignoring the keywords. Example: `CnpjFmt::CnpjFormatter.new(hidden: true, slash_key: '|')`.
- **`options`**: Returns the instance’s `CnpjFmt::CnpjFormatterOptions` (same object used internally).
- **`format(cnpj_input, options = nil, **keywords)`**: Formats a CNPJ value.

  Input is normalized by removing non-alphanumeric characters and uppercasing. If the sanitized length is not exactly **14**, the **`on_fail`** callback is invoked with the original input and a `CnpjFmt::CnpjFormatterException` (`CnpjFmt::CnpjFormatterInputLengthException`); its return value is the result (nothing is thrown for length).

  If the input is not a `String` or an `Array` of strings, **`CnpjFmt::CnpjFormatterInputTypeError`** is raised.

  Per-call `options` and keyword arguments are never merged: a given `options` argument alone fully overrides the instance defaults for this call; otherwise, any given keyword overrides the instance defaults for this call. When neither is given, the instance defaults are used as-is. The instance defaults are never mutated by a per-call override. Passing `options` together with any non-`nil` keyword raises `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException`.

### `CnpjFmt::CnpjFormatterOptions`

Holds all formatter settings, with validation and merge support. Exposes properties: `hidden`, `hidden_key`, `hidden_start`, `hidden_end`, `dot_key`, `slash_key`, `dash_key`, `escape`, `encode`, `on_fail`.

- **`initialize(options = nil, *extra_overrides, **keywords)`**: Optional default options (plain `Hash`, `CnpjFmt::CnpjFormatterOptions` instance, or keyword arguments), plus extra override objects merged in order (later overrides win).
- **`all`**: Returns a shallow `Hash` copy of all current options.
- **`copy`**: Returns a shallow copy of this options instance.
- **`set(options)`**: Updates multiple fields at once; returns `self`. Accepts a `Hash` or another `CnpjFmt::CnpjFormatterOptions` instance. Explicit `nil` values in the update keep the current value.
- **`set_hidden_range(hidden_start, hidden_end)`**: Validates indices in **`[0, 13]`** (inclusive); if `hidden_start > hidden_end`, values are swapped. `nil` arguments fall back to defaults (`DEFAULT_HIDDEN_START` / `DEFAULT_HIDDEN_END`).

**`hidden_start` / `hidden_end`**: Indices refer to the **14-character normalized CNPJ string** (before inserting punctuation). The inclusive range is replaced internally by placeholders, then `hidden_key` is substituted (supports multi-character keys and empty string).

**Key options** (`hidden_key`, `dot_key`, `slash_key`, `dash_key`): Must be strings and must not contain any character in `CnpjFmt::CnpjFormatterOptions::DISALLOWED_KEY_CHARACTERS` (reserved for internal formatting).

### Functional helper

`CnpjFmt.cnpj_fmt` builds a new `CnpjFmt::CnpjFormatter` from the same constructor parameters and calls `format(cnpj_input)` once. Pass either keyword arguments **or** a `Hash`/`CnpjFmt::CnpjFormatterOptions` instance for options — not both (passing `options` with any non-`nil` keyword raises `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException`):

```ruby
require 'cnpj-fmt'

cnpj = '03603568000195'

CnpjFmt.cnpj_fmt(cnpj)                 # => "03.603.568/0001-95"
CnpjFmt.cnpj_fmt(cnpj, hidden: true)   # masked with defaults
CnpjFmt.cnpj_fmt(                      # => "03603568|0001_95"
  cnpj,
  dot_key: '',
  slash_key: '|',
  dash_key: '_'
)
CnpjFmt.cnpj_fmt(cnpj, {               # Hash form
  hidden: true,
  hidden_key: '#'
})
```

### Object-oriented examples

```ruby
require 'cnpj-fmt'

formatter = CnpjFmt::CnpjFormatter.new
cnpj = '03603568000195'

formatter.format(cnpj)   # => "03.603.568/0001-95"
formatter.format(        # => "03.603.###/####-##"
  cnpj,
  hidden: true,
  hidden_key: '#',
  hidden_start: 5,
  hidden_end: 13
)
```

Default options on the instance; per-call overrides:

```ruby
require 'cnpj-fmt'

formatter = CnpjFmt::CnpjFormatter.new(hidden: true)
cnpj = '03603568000195'

formatter.format(cnpj)                  # uses instance masking
formatter.format(cnpj, hidden: false)   # this call only: unmasked
formatter.format(cnpj)                  # back to instance defaults
```

Alphanumeric input and array input:

```ruby
require 'cnpj-fmt'

formatter = CnpjFmt::CnpjFormatter.new

formatter.format('RK0CMT3W000100')   # => "RK.0CM.T3W/0001-00"
formatter.format([                   # => "RK.0CM.T3W/0001-00"
  'RK',
  '0CM',
  'T3W',
  '0001',
  '00'
])
```

### Input formats

**String:** Raw digits and/or letters, or already formatted CNPJ (e.g. `12.345.678/0009-10`, `12.ABC.345/00DE-99`). Non-alphanumeric characters are removed; lowercase letters are uppercased.

**Array of strings:** Each element must be a `String`; values are concatenated (e.g. per digit, grouped segments, or mixed with punctuation — all are stripped during normalization). Non-string elements are not allowed.

### Formatting options

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `hidden` | `Boolean`, `nil` | `false` | When truthy, replaces the inclusive index range `[hidden_start, hidden_end]` on the normalized 14-character string before punctuation is applied |
| `hidden_key` | `String`, `nil` | `'*'` | Replacement for each hidden position (may be multi-character or empty); must not use disallowed key characters |
| `hidden_start` | `Integer`, `nil` | `5` | Start index `0`–`13` (inclusive) |
| `hidden_end` | `Integer`, `nil` | `13` | End index `0`–`13` (inclusive); if `hidden_start > hidden_end`, they are swapped |
| `dot_key` | `String`, `nil` | `'.'` | Separator between groups `XX` / `XXX` / `XXX` |
| `slash_key` | `String`, `nil` | `'/'` | Separator before the branch block |
| `dash_key` | `String`, `nil` | `'-'` | Separator before the last two characters |
| `escape` | `Boolean`, `nil` | `false` | When truthy, HTML-escapes the final string |
| `encode` | `Boolean`, `nil` | `false` | When truthy, URL-encodes the final string (similar to `encodeURIComponent`) |
| `on_fail` | `Proc`, `nil` | see below | `(value, error) -> String` — used when sanitized length ≠ 14 |

Default **`on_fail`** returns an empty string. Signature: `(original_input, error) -> String`, where `error` is a **`CnpjFmt::CnpjFormatterException`** (currently a `CnpjFmt::CnpjFormatterInputLengthException` with `actual_input`, `evaluated_input`, `expected_length`). The callback return value must be a `String`; otherwise **`CnpjFmt::CnpjFormatterOptionsTypeError`** is raised.

Example with all options:

```ruby
require 'cnpj-fmt'

cnpj = '03603568000195'

CnpjFmt.cnpj_fmt(
  cnpj,
  hidden: true,
  hidden_key: '#',
  hidden_start: 5,
  hidden_end: 11,
  dot_key: ' ',
  slash_key: '|',
  dash_key: '_-_',
  escape: true,
  encode: true,
  on_fail: ->(value, _error) { value.to_s }
)
```

### Error handling

Errors fall into two categories:

| Category | Meaning |
|---|---|
| **API misuse** | The caller invoked the library incorrectly (wrong type, or an invalid argument combination). |
| **Domain error** | The call was structurally correct, but a value violates a business rule (length, range, validation). |

Every custom error includes the shared `BrUtilsCommons::Error` marker module. Type errors descend from `BrUtilsCommons::BrUtilsTypeError` (`TypeError`) through this package’s `*TypeError` base; domain errors descend from `BrUtilsCommons::BrUtilsException` (`RangeError`) through this package’s `*Exception` base; argument-combination errors descend directly from `BrUtilsCommons::BrUtilsArgumentError` (`ArgumentError`).

#### Summary

| Class | Inherits from | Category | Trigger condition |
|---|---|---|---|
| `CnpjFmt::CnpjFormatterInputTypeError` | `CnpjFmt::CnpjFormatterTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | API misuse | Raised when the CNPJ input is not a `String` or an `Array` of strings. |
| `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (+ `include BrUtilsCommons::Error`) | API misuse | Raised when CnpjFmt formatter entry points receive both an options instance/Hash and any non-`nil` keyword argument. |
| `CnpjFmt::CnpjFormatterOptionsTypeError` | `CnpjFmt::CnpjFormatterTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | API misuse | Raised when a CNPJ formatting option or the `on_fail` callback result has an invalid type. |
| `CnpjFmt::CnpjFormatterInputLengthException` | `CnpjFmt::CnpjFormatterException < RangeError` (+ `include BrUtilsCommons::Error`) | Domain error | Constructed (not raised) when the sanitized CNPJ input does not contain exactly 14 characters, then passed to `on_fail`. |
| `CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException` | `CnpjFmt::CnpjFormatterException < RangeError` (+ `include BrUtilsCommons::Error`) | Domain error | Raised when a CNPJ formatting key option contains a disallowed character. |
| `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException` | `CnpjFmt::CnpjFormatterException < RangeError` (+ `include BrUtilsCommons::Error`) | Domain error | Raised when `hidden_start` or `hidden_end` falls outside the valid `0`–`13` index range for CNPJ formatting. |

#### `BrUtilsCommons::Error` (marker module)

- **Inheritance:** module marker mixed into every library error via `include` (not a class).
- **Category:** N/A (rescue target only) — not a failure mode by itself.
- **When it is raised:** Never raised directly; included by every custom error the library raises or constructs for `on_fail`.
- **Example:** N/A
- **How to rescue it:**

```ruby
rescue BrUtilsCommons::Error
  # every custom error from any BR Utils package
```

#### `CnpjFmt::CnpjFormatterException`

- **Inheritance:** `CnpjFmt::CnpjFormatterException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error — ancestor for all `cnpj-fmt` domain failures.
- **When it is raised:** Not raised directly; prefer raising or constructing a leaf subclass.
- **Example:** Prefer a concrete leaf subclass over raising `CnpjFmt::CnpjFormatterException` directly.
- **How to rescue it:**

```ruby
rescue CnpjFmt::CnpjFormatterException
  # every domain failure in this package
```

#### `CnpjFmt::CnpjFormatterTypeError`

- **Inheritance:** `CnpjFmt::CnpjFormatterTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — ancestor for type-contract violations.
- **When it is raised:** Not raised directly; prefer raising a leaf subclass.
- **Example:** Prefer `CnpjFmt::CnpjFormatterTypeError` leaf subclasses over raising `CnpjFmt::CnpjFormatterTypeError` directly.
- **How to rescue it:**

```ruby
rescue CnpjFmt::CnpjFormatterTypeError
  # every type-contract violation in this package
```

#### `BrUtilsCommons::BrUtilsArgumentError`

- **Inheritance:** `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — shared ancestor for every invalid argument-combination error across BR Utils packages.
- **When it is raised:** Not raised directly; prefer raising a concrete `*InvalidArgumentCombinationException` leaf.
- **Example:** Prefer a concrete leaf over raising `BrUtilsCommons::BrUtilsArgumentError` directly.
- **How to rescue it:**

```ruby
rescue BrUtilsCommons::BrUtilsArgumentError
  # every invalid argument-combination error across BR Utils packages
```

#### `CnpjFmt::CnpjFormatterInputTypeError`

- **Inheritance:** `CnpjFmt::CnpjFormatterInputTypeError < CnpjFmt::CnpjFormatterTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — the caller passed a value of the wrong type.
- **When it is raised:** Raised when the CNPJ input is not a `String` or an `Array` of strings.
- **Example:**

```ruby
CnpjFmt.cnpj_fmt(12_345)   # raises CnpjFmt::CnpjFormatterInputTypeError
```

- **How to rescue it:**

```ruby
rescue CnpjFmt::CnpjFormatterInputTypeError
  # this exact failure mode

rescue CnpjFmt::CnpjFormatterTypeError
  # broader ancestor covering this family
```

#### `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException`

- **Inheritance:** `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException < BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — the caller mixed mutually exclusive argument patterns.
- **When it is raised:** Raised when CnpjFmt formatter entry points receive both an options instance/Hash and any non-`nil` keyword argument.
- **Example:**

```ruby
CnpjFmt::CnpjFormatter.new({ hidden: true }, slash_key: '|')   # raises CnpjFmt::CnpjFormatterInvalidArgumentCombinationException
```

- **How to rescue it:**

```ruby
rescue CnpjFmt::CnpjFormatterInvalidArgumentCombinationException
  # this exact failure mode

rescue BrUtilsCommons::BrUtilsArgumentError
  # broader ancestor covering this family
```

#### `CnpjFmt::CnpjFormatterOptionsTypeError`

- **Inheritance:** `CnpjFmt::CnpjFormatterOptionsTypeError < CnpjFmt::CnpjFormatterTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — the caller passed a value of the wrong type.
- **When it is raised:** Raised when a CNPJ formatting option or the `on_fail` callback result has an invalid type.
- **Example:**

```ruby
CnpjFmt.cnpj_fmt('12345678000910', hidden: nil)   # raises CnpjFmt::CnpjFormatterOptionsTypeError
```

- **How to rescue it:**

```ruby
rescue CnpjFmt::CnpjFormatterOptionsTypeError
  # this exact failure mode

rescue CnpjFmt::CnpjFormatterTypeError
  # broader ancestor covering this family
```

#### `CnpjFmt::CnpjFormatterInputLengthException`

- **Inheritance:** `CnpjFmt::CnpjFormatterInputLengthException < CnpjFmt::CnpjFormatterException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error — a collection or string length violates a business rule.
- **When it is constructed:** Constructed (not raised) when the sanitized CNPJ input does not contain exactly 14 characters, then passed to `on_fail`.
- **Example:**

```ruby
CnpjFmt::CnpjFormatter.new.format(
  'short',
  on_fail: ->(_value, error) {
    error   # => #<CnpjFmt::CnpjFormatterInputLengthException ...> (a CnpjFmt::CnpjFormatterException)
    'invalid'
  }
)   # => "invalid"
```

- **How to rescue / handle it:**

```ruby
rescue CnpjFmt::CnpjFormatterInputLengthException
  # this exact failure mode

rescue CnpjFmt::CnpjFormatterException
  # broader ancestor covering this family
```

#### `CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException`

- **Inheritance:** `CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException < CnpjFmt::CnpjFormatterException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error — a key option contains a character not allowed in formatting ().
- **When it is raised:** Raised when a CNPJ formatting key option contains a disallowed character.
- **Example:**

```ruby
CnpjFmt.cnpj_fmt('12345678000910', dot_key: 'å')   # raises CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException
```

- **How to rescue it:**

```ruby
rescue CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException
  # this exact failure mode

rescue CnpjFmt::CnpjFormatterException
  # broader ancestor covering this family
```

#### `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException`

- **Inheritance:** `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException < CnpjFmt::CnpjFormatterException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error — a numeric option is outside an accepted domain range.
- **When it is raised:** Raised when `hidden_start` or `hidden_end` falls outside the valid `0`–`13` index range for CNPJ formatting.
- **Example:**

```ruby
CnpjFmt.cnpj_fmt('12345678000910', hidden_start: -1)   # raises CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException
```

- **How to rescue it:**

```ruby
rescue CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException
  # this exact failure mode

rescue CnpjFmt::CnpjFormatterException
  # broader ancestor covering this family
```

#### Rescue granularity

Each level is shown as its own standalone example (do not merge them into one `rescue` ladder — a broad native handler would make narrower clauses unreachable).

```ruby
require 'cnpj-fmt'

# 1) Native class — catches misuse errors of that type kind, including non-library ones.
begin
  CnpjFmt.cnpj_fmt(12_345)
rescue TypeError
  # `CnpjFmt::CnpjFormatterInputTypeError`, `CnpjFmt::CnpjFormatterOptionsTypeError` and any other TypeError (library or not)
end
```

```ruby
require 'cnpj-fmt'

# 1) Native class — catches misuse errors of that kind, including non-library ones.
begin
  CnpjFmt::CnpjFormatter.new({ hidden: true }, slash_key: '|')
rescue ArgumentError
  # `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException` and any other ArgumentError (library or not)
end
```

```ruby
require 'cnpj-fmt'

# 1) Native class — catches domain errors of that kind, including non-library ones.
begin
  CnpjFmt.cnpj_fmt('12345678000910', dot_key: 'å')
rescue RangeError
  # `CnpjFmt::CnpjFormatterInputLengthException`, `CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException`, `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException` and any other RangeError (library or not)
end
```

```ruby
require 'cnpj-fmt'

# 2) Package domain ancestor — catches all business-rule violations from this package.
begin
  CnpjFmt.cnpj_fmt('12345678000910', dot_key: 'å')
rescue CnpjFmt::CnpjFormatterException
  # `CnpjFmt::CnpjFormatterInputLengthException`, `CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException`, `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException`, and other domain leaves from this package
end
```

```ruby
require 'cnpj-fmt'

# 3) BrUtilsCommons::Error — catches everything any BR Utils package raises, regardless of native ancestry.
begin
  CnpjFmt.cnpj_fmt(12_345)
rescue BrUtilsCommons::Error
  # every custom error that includes BrUtilsCommons::Error
end
```

```ruby
require 'cnpj-fmt'

# 4) Specific leaf class — catches only that exact failure mode.
begin
  CnpjFmt.cnpj_fmt(12_345)
rescue CnpjFmt::CnpjFormatterInputTypeError
  # only CnpjFmt::CnpjFormatterInputTypeError
end
```

#### Notable attributes

Structured attributes on raised or constructed errors:

- `CnpjFmt::CnpjFormatterInputLengthException`: `actual_input`, `evaluated_input`, `expected_length`
- `CnpjFmt::CnpjFormatterInputTypeError`: `actual_input`, `actual_type`, `expected_type`
- `CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException`: `option_name`, `actual_input`, `forbidden_characters`
- `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException`: `option_name`, `actual_input`, `min_expected_value`, `max_expected_value`
- `CnpjFmt::CnpjFormatterOptionsTypeError`: `option_name`, `actual_input`, `actual_type`, `expected_type`

## API

### Exports

After `require 'cnpj-fmt'`:

- **`CnpjFmt.cnpj_fmt`**: `(cnpj_input, options = nil, **keywords) -> String` — convenience helper.
- **`CnpjFmt::CnpjFormatter`**: Class to format CNPJ with optional default options; accepts `String` or `Array<String>` in `format`.
- **`CnpjFmt::CnpjFormatterOptions`**: Class holding options; supports merge via constructor, `set`, and keyword arguments.
- **`CnpjFmt::CNPJ_LENGTH`**: `14` (constant).
- **`CnpjFmt::VERSION`**: gem version string.
- **Type predicate**: `CnpjFmt::CnpjInput` — `CnpjFmt::CnpjInput.accept?(value)` / `CnpjFmt::CnpjInput === value` is true only for `String` or `Array<String>`.
- **Errors**: `BrUtilsCommons::Error`, `CnpjFmt::CnpjFormatterException`, `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException`, `CnpjFmt::CnpjFormatterInputTypeError`/`CnpjFmt::CnpjFormatterOptionsTypeError`, `CnpjFmt::CnpjFormatterInputLengthException`, `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException`, `CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException`.

### Other available resources

- **`CnpjFmt::CnpjFormatterOptions::CNPJ_LENGTH`**: `14`.
- **`CnpjFmt::CnpjFormatterOptions::DISALLOWED_KEY_CHARACTERS`**: Characters forbidden in `hidden_key`, `dot_key`, `slash_key`, `dash_key`.
- **`CnpjFmt::CnpjFormatterOptions::DEFAULT_*`**: Default values for each option.
- **`CnpjFmt::CnpjFormatterOptions.default_on_fail`**: Shared default failure callback.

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
