# frozen_string_literal: true

require_relative 'cnpj-fmt/version'
require_relative 'cnpj-fmt/errors'
require_relative 'cnpj-fmt/types'
require_relative 'cnpj-fmt/cnpj_formatter_options'
require_relative 'cnpj-fmt/utils'
require_relative 'cnpj-fmt/cnpj_formatter'
require_relative 'cnpj-fmt/cnpj_fmt'

# Formats a CNPJ (Cadastro Nacional da Pessoa Jurídica) identifier into a
# human-readable string. Supports the 14-character alphanumeric CNPJ format
# (digits and uppercase letters).
#
# Errors fall into two categories:
#
# - *API misuse* — the caller supplied a wrong type or an incompatible argument
#   combination. Raised as {CnpjFmt::CnpjFormatterInputTypeError},
#   {CnpjFmt::CnpjFormatterOptionsTypeError} (under
#   {CnpjFmt::CnpjFormatterTypeError} / +TypeError+), or
#   {CnpjFmt::CnpjFormatterInvalidArgumentCombinationException}.
# - *Domain errors* — the call shape was valid, but a value violates a business
#   rule. Length failures construct
#   {CnpjFmt::CnpjFormatterInputLengthException} and pass it to +on_fail+ as a
#   {CnpjFmt::CnpjFormatterException}. Hidden-range failures raise
#   {CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException}; forbidden key
#   characters raise
#   {CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException}.
#
# Every custom error includes {BrUtilsCommons::Error} so consumers can
# +rescue BrUtilsCommons::Error+ for a library-wide catch.
#
# Public API:
#
# - {CnpjFmt.cnpj_fmt}
# - {CnpjFormatter}, {CnpjFormatterOptions}
# - {CNPJ_LENGTH}, {VERSION}
# - Type predicate: {CnpjFmt::CnpjInput} (+String+ or +Array<String>+)
# - Error marker {BrUtilsCommons::Error}; domain ancestor
#   {CnpjFmt::CnpjFormatterException}; type ancestor
#   {CnpjFmt::CnpjFormatterTypeError}; misuse leaves
#   {CnpjFmt::CnpjFormatterInputTypeError},
#   {CnpjFmt::CnpjFormatterOptionsTypeError}, and
#   {CnpjFmt::CnpjFormatterInvalidArgumentCombinationException}; domain leaves
#   {CnpjFmt::CnpjFormatterInputLengthException},
#   {CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException}, and
#   {CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException}
#
# @example
#   require 'cnpj-fmt'
#
#   CnpjFmt.cnpj_fmt('12345678000910') # => "12.345.678/0009-10"
module CnpjFmt
  # The standard length of a CNPJ (Cadastro Nacional da Pessoa Jurídica)
  # identifier (14 alphanumeric characters).
  CNPJ_LENGTH = CnpjFormatterOptions::CNPJ_LENGTH
end
