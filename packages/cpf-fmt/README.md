![cpf-fmt for Ruby](https://br-utils.vercel.app/img/cover_cpf-fmt.jpg)

[![Gem Version](https://img.shields.io/gem/v/cpf-fmt)](https://rubygems.org/gems/cpf-fmt)
[![Gem Downloads](https://img.shields.io/gem/dt/cpf-fmt)](https://rubygems.org/gems/cpf-fmt)
[![Ruby Version](https://img.shields.io/gem/rv/cpf-fmt)](https://www.ruby-lang.org/)
[![Test Status](https://img.shields.io/github/actions/workflow/status/LacusSolutions/br-utils-ruby/ci.yml?label=ci/cd)](https://github.com/LacusSolutions/br-utils-ruby/actions)
[![Last Update Date](https://img.shields.io/github/last-commit/LacusSolutions/br-utils-ruby)](https://github.com/LacusSolutions/br-utils-ruby)
[![Project License](https://img.shields.io/github/license/LacusSolutions/br-utils-ruby)](https://github.com/LacusSolutions/br-utils-ruby/blob/main/LICENSE)

> 🌎 [Acessar documentação em português](./README.pt.md)

A Ruby utility to format CPF (Brazilian Individual's Taxpayer ID).

## Ruby Support

| ![Ruby 3.1](https://img.shields.io/badge/Ruby-3.1-CC342D?logo=ruby&logoColor=white) | ![Ruby 3.2](https://img.shields.io/badge/Ruby-3.2-CC342D?logo=ruby&logoColor=white) | ![Ruby 3.3](https://img.shields.io/badge/Ruby-3.3-CC342D?logo=ruby&logoColor=white) | ![Ruby 3.4](https://img.shields.io/badge/Ruby-3.4-CC342D?logo=ruby&logoColor=white) | ![Ruby 4.0](https://img.shields.io/badge/Ruby-4.0-CC342D?logo=ruby&logoColor=white) |
| --- | --- | --- | --- | --- |
| Passing ✔ | Passing ✔ | Passing ✔ | Passing ✔ | Passing ✔ |

## Features

- ✅ **Flexible input**: Accepts `String` or `Array` of strings; array elements are concatenated in order
- ✅ **Format agnostic**: Strips non-digit characters before formatting (letters and punctuation are discarded)
- ✅ **Custom delimiters**: `dot_key` and `dash_key` may be empty, single-, or multi-character strings
- ✅ **Masking**: Optional hiding of a digit range with a configurable replacement string (`hidden`, `hidden_key`, `hidden_start`, `hidden_end`)
- ✅ **HTML & URL output**: Optional `escape` (HTML entities) and `encode` (URI component encoding, similar to JavaScript `encodeURIComponent`)
- ✅ **Length errors without throwing**: Invalid length after sanitization is handled via `on_fail` (default returns an empty string)
- ✅ **Minimal dependencies**: Only [`br-utils-commons`](https://rubygems.org/gems/br-utils-commons)
- ✅ **Error handling**: API misuse vs domain errors with a `BrUtilsCommons::Error` marker for library-wide rescue

## Installation

Install the gem directly:

```bash
gem install cpf-fmt
```

Or add it to your `Gemfile` and run `bundle install`:

```ruby
gem 'cpf-fmt'
```

## Require

```ruby
require 'cpf-fmt'
```

## Quick Start

```ruby
require 'cpf-fmt'

formatter = CpfFmt::CpfFormatter.new

formatter.format('03603568195')      # => "036.035.681-95"
formatter.format('123.456.789-10')   # => "123.456.789-10"
formatter.format('12345678910')      # => "123.456.789-10"
```

Basic helper usage:

```ruby
require 'cpf-fmt'

cpf = '03603568195'

CpfFmt.cpf_fmt(cpf)                 # => "036.035.681-95"
CpfFmt.cpf_fmt(cpf, hidden: true)   # => "036.***.***-**"
CpfFmt.cpf_fmt(                     # => "036035681_95"
  cpf,
  dot_key: '',
  dash_key: '_'
)
```

## Usage

The main entry points are the class `CpfFmt::CpfFormatter`, the options class `CpfFmt::CpfFormatterOptions`, and the helper `CpfFmt.cpf_fmt`.

### `CpfFmt::CpfFormatter`

- **`initialize(options = nil, **keywords)`**: Optional default formatting options. When `options` is given (a `CpfFmt::CpfFormatterOptions` instance or a `Hash`) alone, it determines the default options; a `CpfFmt::CpfFormatterOptions` instance is stored by reference (mutating it later affects future `format` calls that do not pass per-call options), while a `Hash` builds a new instance. When `options` is omitted (`nil`), the default options are built exclusively from the keyword arguments (`hidden:`, `hidden_key:`, `dot_key:`, …). Passing `options` together with any non-`nil` keyword raises `CpfFmt::CpfFormatterInvalidArgumentCombinationException` instead of silently ignoring the keywords. Example: `CpfFmt::CpfFormatter.new(hidden: true, dash_key: '_')`.
- **`options`**: Returns the instance’s `CpfFmt::CpfFormatterOptions` (same object used internally).
- **`format(cpf_input, options = nil, **keywords)`**: Formats a CPF value.

  Input is normalized by removing non-digit characters. If the sanitized length is not exactly **11**, the **`on_fail`** callback is invoked with the original input and a `CpfFmt::CpfFormatterException` (`CpfFmt::CpfFormatterInputLengthException`); its return value is the result (nothing is thrown for length).

  If the input is not a `String` or an `Array` of strings, **`CpfFmt::CpfFormatterInputTypeError`** is raised.

  Per-call `options` and keyword arguments are never merged: a given `options` argument alone fully overrides the instance defaults for this call; otherwise, any given keyword overrides the instance defaults for this call. When neither is given, the instance defaults are used as-is. The instance defaults are never mutated by a per-call override. Passing `options` together with any non-`nil` keyword raises `CpfFmt::CpfFormatterInvalidArgumentCombinationException`.

### `CpfFmt::CpfFormatterOptions`

Holds all formatter settings, with validation and merge support. Exposes properties: `hidden`, `hidden_key`, `hidden_start`, `hidden_end`, `dot_key`, `dash_key`, `escape`, `encode`, `on_fail`.

- **`initialize(options = nil, *extra_overrides, **keywords)`**: Optional default options (plain `Hash`, `CpfFmt::CpfFormatterOptions` instance, or keyword arguments), plus extra override objects merged in order (later overrides win).
- **`all`**: Returns a shallow `Hash` copy of all current options.
- **`copy`**: Returns a shallow copy of this options instance.
- **`set(options)`**: Updates multiple fields at once; returns `self`. Accepts a `Hash` or another `CpfFmt::CpfFormatterOptions` instance. Explicit `nil` values in the update keep the current value.
- **`set_hidden_range(hidden_start, hidden_end)`**: Validates indices in **`[0, 10]`** (inclusive); if `hidden_start > hidden_end`, values are swapped. `nil` arguments fall back to defaults (`DEFAULT_HIDDEN_START` / `DEFAULT_HIDDEN_END`).

**`hidden_start` / `hidden_end`**: Indices refer to the **11-digit normalized CPF string** (before inserting punctuation). The inclusive range is replaced internally by placeholders, then `hidden_key` is substituted (supports multi-character keys and empty string).

**Key options** (`hidden_key`, `dot_key`, `dash_key`): Must be strings and must not contain any character in `CpfFmt::CpfFormatterOptions::DISALLOWED_KEY_CHARACTERS` (reserved for internal formatting).

### Functional helper

`CpfFmt.cpf_fmt` builds a new `CpfFmt::CpfFormatter` from the same constructor parameters and calls `format(cpf_input)` once. Pass either keyword arguments **or** a `Hash`/`CpfFmt::CpfFormatterOptions` instance for options — not both (passing `options` with any non-`nil` keyword raises `CpfFmt::CpfFormatterInvalidArgumentCombinationException`):

```ruby
require 'cpf-fmt'

cpf = '03603568195'

CpfFmt.cpf_fmt(cpf)                 # => "036.035.681-95"
CpfFmt.cpf_fmt(cpf, hidden: true)   # masked with defaults
CpfFmt.cpf_fmt(                     # => "036035681_95"
  cpf,
  dot_key: '',
  dash_key: '_'
)
CpfFmt.cpf_fmt(cpf, {               # Hash form
  hidden: true,
  hidden_key: '#'
})
```

### Object-oriented examples

```ruby
require 'cpf-fmt'

formatter = CpfFmt::CpfFormatter.new
cpf = '12345678910'

formatter.format(cpf)   # => "123.456.789-10"
formatter.format(       # => "123.###.###-##"
  cpf,
  hidden: true,
  hidden_key: '#',
  hidden_start: 3,
  hidden_end: 10
)
```

Default options on the instance; per-call overrides:

```ruby
require 'cpf-fmt'

formatter = CpfFmt::CpfFormatter.new(hidden: true)
cpf = '12345678910'

formatter.format(cpf)                  # uses instance masking
formatter.format(cpf, hidden: false)   # this call only: unmasked
formatter.format(cpf)                  # back to instance defaults
```

Array input:

```ruby
require 'cpf-fmt'

formatter = CpfFmt::CpfFormatter.new

formatter.format([                   # => "123.456.789-10"
  '123',
  '456',
  '789',
  '10'
])
```

### Input formats

**String:** Raw digits, or already formatted CPF (e.g. `123.456.789-10`, `123 456 789 10`). Non-digit characters are removed; leading zeros are preserved.

**Array of strings:** Each element must be a `String`; values are concatenated (e.g. per digit, grouped segments, or mixed with punctuation — all non-digits are stripped during normalization). Non-string elements are not allowed.

### Formatting options

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `hidden` | `Boolean`, `nil` | `false` | When truthy, replaces the inclusive index range `[hidden_start, hidden_end]` on the normalized 11-digit string before punctuation is applied |
| `hidden_key` | `String`, `nil` | `'*'` | Replacement for each hidden position (may be multi-character or empty); must not use disallowed key characters |
| `hidden_start` | `Integer`, `nil` | `3` | Start index `0`–`10` (inclusive) |
| `hidden_end` | `Integer`, `nil` | `10` | End index `0`–`10` (inclusive); if `hidden_start > hidden_end`, they are swapped |
| `dot_key` | `String`, `nil` | `'.'` | Separator after the 3rd and 6th digits |
| `dash_key` | `String`, `nil` | `'-'` | Separator after the 9th digit |
| `escape` | `Boolean`, `nil` | `false` | When truthy, HTML-escapes the final string |
| `encode` | `Boolean`, `nil` | `false` | When truthy, URL-encodes the final string (similar to `encodeURIComponent`) |
| `on_fail` | `Proc`, `nil` | see below | `(value, error) -> String` — used when sanitized length ≠ 11 |

Default **`on_fail`** returns an empty string. Signature: `(original_input, error) -> String`, where `error` is a **`CpfFmt::CpfFormatterException`** (currently a `CpfFmt::CpfFormatterInputLengthException` with `actual_input`, `evaluated_input`, `expected_length`). The callback return value must be a `String`; otherwise **`CpfFmt::CpfFormatterOptionsTypeError`** is raised.

Example with all options:

```ruby
require 'cpf-fmt'

cpf = '12345678910'

CpfFmt.cpf_fmt(
  cpf,
  hidden: true,
  hidden_key: '#',
  hidden_start: 3,
  hidden_end: 9,
  dot_key: ' ',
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
| `CpfFmt::CpfFormatterInputTypeError` | `CpfFmt::CpfFormatterTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | API misuse | Raised when the CPF input is not a `String` or an `Array` of strings. |
| `CpfFmt::CpfFormatterInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (+ `include BrUtilsCommons::Error`) | API misuse | Raised when CpfFmt formatter entry points receive both an options instance/Hash and any non-`nil` keyword argument. |
| `CpfFmt::CpfFormatterOptionsTypeError` | `CpfFmt::CpfFormatterTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | API misuse | Raised when a CPF formatting option or the `on_fail` callback result has an invalid type. |
| `CpfFmt::CpfFormatterInputLengthException` | `CpfFmt::CpfFormatterException < RangeError` (+ `include BrUtilsCommons::Error`) | Domain error | Constructed (not raised) when the sanitized CPF input does not contain exactly 11 characters, then passed to `on_fail`. |
| `CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException` | `CpfFmt::CpfFormatterException < RangeError` (+ `include BrUtilsCommons::Error`) | Domain error | Raised when a CPF formatting key option contains a disallowed character. |
| `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException` | `CpfFmt::CpfFormatterException < RangeError` (+ `include BrUtilsCommons::Error`) | Domain error | Raised when `hidden_start` or `hidden_end` falls outside the valid `0`–`10` index range for CPF formatting. |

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

#### `CpfFmt::CpfFormatterException`

- **Inheritance:** `CpfFmt::CpfFormatterException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error — ancestor for all `cpf-fmt` domain failures.
- **When it is raised:** Not raised directly; prefer raising or constructing a leaf subclass.
- **Example:** Prefer a concrete leaf subclass over raising `CpfFmt::CpfFormatterException` directly.
- **How to rescue it:**

```ruby
rescue CpfFmt::CpfFormatterException
  # every domain failure in this package
```

#### `CpfFmt::CpfFormatterTypeError`

- **Inheritance:** `CpfFmt::CpfFormatterTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — ancestor for type-contract violations.
- **When it is raised:** Not raised directly; prefer raising a leaf subclass.
- **Example:** Prefer `CpfFmt::CpfFormatterTypeError` leaf subclasses over raising `CpfFmt::CpfFormatterTypeError` directly.
- **How to rescue it:**

```ruby
rescue CpfFmt::CpfFormatterTypeError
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

#### `CpfFmt::CpfFormatterInputTypeError`

- **Inheritance:** `CpfFmt::CpfFormatterInputTypeError < CpfFmt::CpfFormatterTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — the caller passed a value of the wrong type.
- **When it is raised:** Raised when the CPF input is not a `String` or an `Array` of strings.
- **Example:**

```ruby
CpfFmt.cpf_fmt(12_345)   # raises CpfFmt::CpfFormatterInputTypeError
```

- **How to rescue it:**

```ruby
rescue CpfFmt::CpfFormatterInputTypeError
  # this exact failure mode

rescue CpfFmt::CpfFormatterTypeError
  # broader ancestor covering this family
```

#### `CpfFmt::CpfFormatterInvalidArgumentCombinationException`

- **Inheritance:** `CpfFmt::CpfFormatterInvalidArgumentCombinationException < BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — the caller mixed mutually exclusive argument patterns.
- **When it is raised:** Raised when CpfFmt formatter entry points receive both an options instance/Hash and any non-`nil` keyword argument.
- **Example:**

```ruby
CpfFmt::CpfFormatter.new({ hidden: true }, dash_key: '|')   # raises CpfFmt::CpfFormatterInvalidArgumentCombinationException
```

- **How to rescue it:**

```ruby
rescue CpfFmt::CpfFormatterInvalidArgumentCombinationException
  # this exact failure mode

rescue BrUtilsCommons::BrUtilsArgumentError
  # broader ancestor covering this family
```

#### `CpfFmt::CpfFormatterOptionsTypeError`

- **Inheritance:** `CpfFmt::CpfFormatterOptionsTypeError < CpfFmt::CpfFormatterTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — the caller passed a value of the wrong type.
- **When it is raised:** Raised when a CPF formatting option or the `on_fail` callback result has an invalid type.
- **Example:**

```ruby
CpfFmt.cpf_fmt('12345678910', hidden: nil)   # raises CpfFmt::CpfFormatterOptionsTypeError
```

- **How to rescue it:**

```ruby
rescue CpfFmt::CpfFormatterOptionsTypeError
  # this exact failure mode

rescue CpfFmt::CpfFormatterTypeError
  # broader ancestor covering this family
```

#### `CpfFmt::CpfFormatterInputLengthException`

- **Inheritance:** `CpfFmt::CpfFormatterInputLengthException < CpfFmt::CpfFormatterException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error — a collection or string length violates a business rule.
- **When it is constructed:** Constructed (not raised) when the sanitized CPF input does not contain exactly 11 characters, then passed to `on_fail`.
- **Example:**

```ruby
CpfFmt::CpfFormatter.new.format(
  'short',
  on_fail: ->(_value, error) {
    error   # => #<CpfFmt::CpfFormatterInputLengthException ...> (a CpfFmt::CpfFormatterException)
    'invalid'
  }
)   # => "invalid"
```

- **How to rescue / handle it:**

```ruby
rescue CpfFmt::CpfFormatterInputLengthException
  # this exact failure mode

rescue CpfFmt::CpfFormatterException
  # broader ancestor covering this family
```

#### `CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException`

- **Inheritance:** `CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException < CpfFmt::CpfFormatterException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error — a key option contains a character not allowed in formatting ().
- **When it is raised:** Raised when a CPF formatting key option contains a disallowed character.
- **Example:**

```ruby
CpfFmt.cpf_fmt('12345678910', dot_key: 'å')   # raises CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException
```

- **How to rescue it:**

```ruby
rescue CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException
  # this exact failure mode

rescue CpfFmt::CpfFormatterException
  # broader ancestor covering this family
```

#### `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException`

- **Inheritance:** `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException < CpfFmt::CpfFormatterException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error — a numeric option is outside an accepted domain range.
- **When it is raised:** Raised when `hidden_start` or `hidden_end` falls outside the valid `0`–`10` index range for CPF formatting.
- **Example:**

```ruby
CpfFmt.cpf_fmt('12345678910', hidden_start: -1)   # raises CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException
```

- **How to rescue it:**

```ruby
rescue CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException
  # this exact failure mode

rescue CpfFmt::CpfFormatterException
  # broader ancestor covering this family
```

#### Rescue granularity

Each level is shown as its own standalone example (do not merge them into one `rescue` ladder — a broad native handler would make narrower clauses unreachable).

```ruby
require 'cpf-fmt'

# 1) Native class — catches misuse errors of that type kind, including non-library ones.
begin
  CpfFmt.cpf_fmt(12_345)
rescue TypeError
  # `CpfFmt::CpfFormatterInputTypeError`, `CpfFmt::CpfFormatterOptionsTypeError` and any other TypeError (library or not)
end
```

```ruby
require 'cpf-fmt'

# 1) Native class — catches misuse errors of that kind, including non-library ones.
begin
  CpfFmt::CpfFormatter.new({ hidden: true }, dash_key: '|')
rescue ArgumentError
  # `CpfFmt::CpfFormatterInvalidArgumentCombinationException` and any other ArgumentError (library or not)
end
```

```ruby
require 'cpf-fmt'

# 1) Native class — catches domain errors of that kind, including non-library ones.
begin
  CpfFmt.cpf_fmt('12345678910', dot_key: 'å')
rescue RangeError
  # `CpfFmt::CpfFormatterInputLengthException`, `CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException`, `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException` and any other RangeError (library or not)
end
```

```ruby
require 'cpf-fmt'

# 2) Package domain ancestor — catches all business-rule violations from this package.
begin
  CpfFmt.cpf_fmt('12345678910', dot_key: 'å')
rescue CpfFmt::CpfFormatterException
  # `CpfFmt::CpfFormatterInputLengthException`, `CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException`, `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException`, and other domain leaves from this package
end
```

```ruby
require 'cpf-fmt'

# 3) BrUtilsCommons::Error — catches everything any BR Utils package raises, regardless of native ancestry.
begin
  CpfFmt.cpf_fmt(12_345)
rescue BrUtilsCommons::Error
  # every custom error that includes BrUtilsCommons::Error
end
```

```ruby
require 'cpf-fmt'

# 4) Specific leaf class — catches only that exact failure mode.
begin
  CpfFmt.cpf_fmt(12_345)
rescue CpfFmt::CpfFormatterInputTypeError
  # only CpfFmt::CpfFormatterInputTypeError
end
```

#### Notable attributes

Structured attributes on raised or constructed errors:

- `CpfFmt::CpfFormatterInputLengthException`: `actual_input`, `evaluated_input`, `expected_length`
- `CpfFmt::CpfFormatterInputTypeError`: `actual_input`, `actual_type`, `expected_type`
- `CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException`: `option_name`, `actual_input`, `forbidden_characters`
- `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException`: `option_name`, `actual_input`, `min_expected_value`, `max_expected_value`
- `CpfFmt::CpfFormatterOptionsTypeError`: `option_name`, `actual_input`, `actual_type`, `expected_type`

## API

### Exports

After `require 'cpf-fmt'`:

- **`CpfFmt.cpf_fmt`**: `(cpf_input, options = nil, **keywords) -> String` — convenience helper.
- **`CpfFmt::CpfFormatter`**: Class to format CPF with optional default options; accepts `String` or `Array<String>` in `format`.
- **`CpfFmt::CpfFormatterOptions`**: Class holding options; supports merge via constructor, `set`, and keyword arguments.
- **`CpfFmt::CPF_LENGTH`**: `11` (constant).
- **`CpfFmt::VERSION`**: gem version string.
- **Type predicate**: `CpfFmt::CpfInput` — `CpfFmt::CpfInput.accept?(value)` / `CpfFmt::CpfInput === value` is true only for `String` or `Array<String>`.
- **Errors**: `BrUtilsCommons::Error`, `CpfFmt::CpfFormatterException`, `CpfFmt::CpfFormatterInvalidArgumentCombinationException`, `CpfFmt::CpfFormatterInputTypeError`/`CpfFmt::CpfFormatterOptionsTypeError`, `CpfFmt::CpfFormatterInputLengthException`, `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException`, `CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException`.

### Other available resources

- **`CpfFmt::CpfFormatterOptions::CPF_LENGTH`**: `11`.
- **`CpfFmt::CpfFormatterOptions::DISALLOWED_KEY_CHARACTERS`**: Characters forbidden in `hidden_key`, `dot_key`, `dash_key`.
- **`CpfFmt::CpfFormatterOptions::DEFAULT_*`**: Default values for each option.
- **`CpfFmt::CpfFormatterOptions.default_on_fail`**: Shared default failure callback.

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
