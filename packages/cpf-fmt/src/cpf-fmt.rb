# frozen_string_literal: true

require_relative 'cpf-fmt/version'
require_relative 'cpf-fmt/errors'
require_relative 'cpf-fmt/types'
require_relative 'cpf-fmt/cpf_formatter_options'
require_relative 'cpf-fmt/utils'
require_relative 'cpf-fmt/cpf_formatter'
require_relative 'cpf-fmt/cpf_fmt'

# Formats a CPF (Cadastro de Pessoas Físicas) identifier into a human-readable
# string. Supports the 11-digit CPF format (digits only after sanitization).
#
# Errors fall into two categories:
#
# - *API misuse* — the caller supplied a wrong type or an incompatible argument
#   combination. Raised as {CpfFmt::CpfFormatterInputTypeError},
#   {CpfFmt::CpfFormatterOptionsTypeError} (under
#   {CpfFmt::CpfFormatterTypeError} / +TypeError+), or
#   {CpfFmt::CpfFormatterInvalidArgumentCombinationException}.
# - *Domain errors* — the call shape was valid, but a value violates a business
#   rule. Length failures construct
#   {CpfFmt::CpfFormatterInputLengthException} and pass it to +on_fail+ as a
#   {CpfFmt::CpfFormatterException}. Hidden-range failures raise
#   {CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException}; forbidden key
#   characters raise
#   {CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException}.
#
# Every custom error includes {BrUtilsCommons::Error} so consumers can
# +rescue BrUtilsCommons::Error+ for a library-wide catch.
#
# Public API:
#
# - {CpfFmt.cpf_fmt}
# - {CpfFormatter}, {CpfFormatterOptions}
# - {CPF_LENGTH}, {VERSION}
# - Type predicate: {CpfFmt::CpfInput} (+String+ or +Array<String>+)
# - Error marker {BrUtilsCommons::Error}; domain ancestor
#   {CpfFmt::CpfFormatterException}; type ancestor
#   {CpfFmt::CpfFormatterTypeError}; misuse leaves
#   {CpfFmt::CpfFormatterInputTypeError},
#   {CpfFmt::CpfFormatterOptionsTypeError}, and
#   {CpfFmt::CpfFormatterInvalidArgumentCombinationException}; domain leaves
#   {CpfFmt::CpfFormatterInputLengthException},
#   {CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException}, and
#   {CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException}
#
# @example
#   require 'cpf-fmt'
#
#   CpfFmt.cpf_fmt('12345678910') # => "123.456.789-10"
module CpfFmt
  # The standard length of a CPF (Cadastro de Pessoas Físicas) identifier
  # (11 digits).
  CPF_LENGTH = CpfFormatterOptions::CPF_LENGTH
end
