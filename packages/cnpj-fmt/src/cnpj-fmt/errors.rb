# frozen_string_literal: true

require 'br-utils-commons'

module CnpjFmt
  # Canonical error classes defined in {BrUtilsCommons}, re-exported under the
  # {CnpjFmt} namespace.

  # Base exception for all +cnpj-fmt+ domain errors.
  CnpjFormatterException = BrUtilsCommons::CnpjFormatterException

  # Base class for all +cnpj-fmt+ type errors.
  CnpjFormatterTypeError = BrUtilsCommons::CnpjFormatterTypeError

  # Error raised when the CNPJ input has the wrong type.
  CnpjFormatterInputTypeError = BrUtilsCommons::CnpjFormatterInputTypeError

  # Error raised when a CNPJ formatting option has an invalid type.
  CnpjFormatterOptionsTypeError = BrUtilsCommons::CnpjFormatterOptionsTypeError

  # Error raised when options and keyword overrides are both provided.
  CnpjFormatterInvalidArgumentCombinationException =
    BrUtilsCommons::CnpjFormatterInvalidArgumentCombinationException

  # Exception raised when a hidden index option is out of range.
  CnpjFormatterOptionsHiddenRangeInvalidException = BrUtilsCommons::CnpjFormatterOptionsHiddenRangeInvalidException

  # Exception constructed when the sanitized input does not have the required length.
  CnpjFormatterInputLengthException = BrUtilsCommons::CnpjFormatterInputLengthException

  # Exception raised when a key option contains a disallowed character.
  CnpjFormatterOptionsForbiddenKeyCharacterException =
    BrUtilsCommons::CnpjFormatterOptionsForbiddenKeyCharacterException
end
