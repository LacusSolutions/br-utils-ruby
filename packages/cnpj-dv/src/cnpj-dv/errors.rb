# frozen_string_literal: true

require 'br-utils-commons'

module CnpjDV
  # Canonical error classes defined in {BrUtilsCommons}, re-exported under the
  # {CnpjDV} namespace.

  # Base exception for all +cnpj-dv+ domain errors.
  CnpjCheckDigitsException = BrUtilsCommons::CnpjCheckDigitsException

  # Base class for all +cnpj-dv+ type errors.
  CnpjCheckDigitsTypeError = BrUtilsCommons::CnpjCheckDigitsTypeError

  # Error raised when the CNPJ input has the wrong type.
  CnpjCheckDigitsInputTypeError = BrUtilsCommons::CnpjCheckDigitsInputTypeError

  # Exception raised when the CNPJ input does not have the required length.
  CnpjCheckDigitsInputLengthException = BrUtilsCommons::CnpjCheckDigitsInputLengthException

  # Exception raised when the CNPJ input violates a non-length eligibility rule.
  CnpjCheckDigitsInputInvalidException = BrUtilsCommons::CnpjCheckDigitsInputInvalidException
end
