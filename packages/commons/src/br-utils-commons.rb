# frozen_string_literal: true

require_relative 'br-utils-commons/version'
require_relative 'br-utils-commons/describe_type'
require_relative 'br-utils-commons/generate_random_sequence'
require_relative 'br-utils-commons/errors'

# General-purpose utility library shared by BR Utils packages: type description,
# random sequence generation, and the canonical error hierarchy. Public
# functions live on +BrUtilsCommons+; error classes live under the same module
# and are re-exported by each package's namespace.
#
# Errors:
#
# - *Domain errors* — {BrUtilsCommons::BrUtilsException} (+RangeError+) and its
#   CNPJ/CPF package hierarchies.
# - *API misuse errors* — {BrUtilsCommons::BrUtilsTypeError} (+TypeError+),
#   {BrUtilsCommons::BrUtilsArgumentError} (+ArgumentError+), and their package
#   hierarchies.
# - *Library-wide rescue* — every custom error includes
#   {BrUtilsCommons::Error}.
# - {BrUtilsCommons.generate_random_sequence} raises Ruby's native
#   +ArgumentError+ for a negative +size+ or an unknown sequence +type+.
#   {BrUtilsCommons.describe_type} never raises.
#
# Public API:
#
# - {BrUtilsCommons.describe_type}
# - {BrUtilsCommons.generate_random_sequence}
# - {BrUtilsCommons::NUMERIC_CHARACTERS}, {BrUtilsCommons::ALPHABETIC_CHARACTERS},
#   {BrUtilsCommons::ALPHANUMERIC_CHARACTERS}, {BrUtilsCommons::SEQUENCE_CHARACTER_SETS}
# - {BrUtilsCommons::VERSION}
# - Error marker {BrUtilsCommons::Error}; roots
#   {BrUtilsCommons::BrUtilsException}, {BrUtilsCommons::BrUtilsTypeError},
#   {BrUtilsCommons::BrUtilsArgumentError}; package bases and leaves for CNPJ
#   and CPF domains
#
# @example
#   require 'br-utils-commons'
#
#   BrUtilsCommons.describe_type(nil) # => 'nil'
#   BrUtilsCommons.generate_random_sequence(8) # => e.g. '8ZFB2K09'
module BrUtilsCommons
end
