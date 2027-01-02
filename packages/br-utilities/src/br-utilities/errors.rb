# frozen_string_literal: true

require 'br-utils-commons'

class BrUtils
  # Canonical error classes defined in {BrUtilsCommons}, re-exported under the
  # {BrUtils} namespace.

  # Base exception for all +br-utilities+ domain errors.
  BrUtilsException = BrUtilsCommons::BrUtilsException

  # Base class for all +br-utilities+ type errors.
  BrUtilsTypeError = BrUtilsCommons::BrUtilsTypeError

  # Base class for all +br-utilities+ argument-combination errors.
  BrUtilsArgumentError = BrUtilsCommons::BrUtilsArgumentError

  # Error raised when a +br-utilities+ settings argument has the wrong type.
  BrUtilsTypeMismatchError = BrUtilsCommons::BrUtilsTypeMismatchError

  # Error raised when settings and keyword overrides are both provided.
  BrUtilsInvalidArgumentCombinationException = BrUtilsCommons::BrUtilsInvalidArgumentCombinationException
end
