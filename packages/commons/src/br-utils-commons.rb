# frozen_string_literal: true

require_relative 'br-utils-commons/version'
require_relative 'br-utils-commons/describe_type'
require_relative 'br-utils-commons/generate_random_sequence'

# General-purpose utility library: type description and random sequence
# generation. All entry points are module functions on +BrUtilsCommons+.
#
# Errors use Ruby's standard +ArgumentError+ only (there are no custom error
# classes):
#
# - *Argument errors* — {BrUtilsCommons.generate_random_sequence} raises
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
#
# @example
#   require 'br-utils-commons'
#
#   BrUtilsCommons.describe_type(nil) # => 'nil'
#   BrUtilsCommons.generate_random_sequence(8) # => e.g. '8ZFB2K09'
module BrUtilsCommons
end
