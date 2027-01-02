# frozen_string_literal: true

require 'br-utils-commons'

module CpfDV
  # Canonical error classes defined in {BrUtilsCommons}, re-exported under the
  # {CpfDV} namespace.

  # Base exception for all +cpf-dv+ domain errors.
  CpfCheckDigitsException = BrUtilsCommons::CpfCheckDigitsException

  # Base class for all +cpf-dv+ type errors.
  CpfCheckDigitsTypeError = BrUtilsCommons::CpfCheckDigitsTypeError

  # Error raised when the CPF input has the wrong type.
  CpfCheckDigitsInputTypeError = BrUtilsCommons::CpfCheckDigitsInputTypeError

  # Exception raised when the CPF input does not have the required length.
  CpfCheckDigitsInputLengthException = BrUtilsCommons::CpfCheckDigitsInputLengthException

  # Exception raised when the CPF input violates a non-length eligibility rule.
  CpfCheckDigitsInputInvalidException = BrUtilsCommons::CpfCheckDigitsInputInvalidException
end
