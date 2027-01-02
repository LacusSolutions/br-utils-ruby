# frozen_string_literal: true

require 'br-utils-commons'

module CpfFmt
  # Canonical error classes defined in {BrUtilsCommons}, re-exported under the
  # {CpfFmt} namespace.

  # Base exception for all +cpf-fmt+ domain errors.
  CpfFormatterException = BrUtilsCommons::CpfFormatterException

  # Base class for all +cpf-fmt+ type errors.
  CpfFormatterTypeError = BrUtilsCommons::CpfFormatterTypeError

  # Error raised when the CPF input has the wrong type.
  CpfFormatterInputTypeError = BrUtilsCommons::CpfFormatterInputTypeError

  # Error raised when a CPF formatting option has an invalid type.
  CpfFormatterOptionsTypeError = BrUtilsCommons::CpfFormatterOptionsTypeError

  # Error raised when options and keyword overrides are both provided.
  CpfFormatterInvalidArgumentCombinationException = BrUtilsCommons::CpfFormatterInvalidArgumentCombinationException

  # Exception raised when a hidden index option is out of range.
  CpfFormatterOptionsHiddenRangeInvalidException = BrUtilsCommons::CpfFormatterOptionsHiddenRangeInvalidException

  # Exception constructed when the sanitized input does not have the required length.
  CpfFormatterInputLengthException = BrUtilsCommons::CpfFormatterInputLengthException

  # Exception raised when a key option contains a disallowed character.
  CpfFormatterOptionsForbiddenKeyCharacterException =
    BrUtilsCommons::CpfFormatterOptionsForbiddenKeyCharacterException
end
