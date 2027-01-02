# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BrUtils::BrUtilsTypeMismatchError do
  subject(:error) { described_class.new('not-a-hash') }

  it 'is a TypeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(TypeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'exposes type attributes and preserves the message wording' do
    aggregate_failures do
      expect(error.actual_input).to eq('not-a-hash')
      expect(error.actual_type).to eq('string')
      expect(error.expected_type).to eq('hash')
      expect(error.message).to eq('BrUtils settings must be a Hash. Got string.')
    end
  end

  it 'is the same class object as the commons definition' do
    expect(described_class).to equal(BrUtilsCommons::BrUtilsTypeMismatchError)
  end
end

RSpec.describe BrUtils::BrUtilsInvalidArgumentCombinationException do
  subject(:error) { described_class.new('invalid combination') }

  it 'is an ArgumentError under BrUtilsArgumentError' do
    aggregate_failures do
      expect(error).to be_a(ArgumentError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsArgumentError)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'is the same class object as the commons definition' do
    expect(described_class).to equal(BrUtilsCommons::BrUtilsInvalidArgumentCombinationException)
  end
end

RSpec.describe 'BrUtils error namespace' do
  it 'removes the package-specific Error marker' do
    expect(BrUtils.const_defined?(:Error)).to be(false)
  end

  it 'removes removed error shortcut aliases' do
    aggregate_failures do
      expect(BrUtils.const_defined?(:CpfFormatterError)).to be(false)
      expect(BrUtils.const_defined?(:CnpjFormatterError)).to be(false)
      expect(BrUtils.const_defined?(:CpfGeneratorError)).to be(false)
      expect(BrUtils.const_defined?(:CnpjGeneratorError)).to be(false)
      expect(BrUtils.const_defined?(:CpfValidatorError)).to be(false)
      expect(BrUtils.const_defined?(:CnpjValidatorError)).to be(false)
    end
  end

  it 'allows cross-package rescue through BrUtilsCommons::Error' do
    expect do
      raise BrUtils::BrUtilsTypeMismatchError, 'not-a-hash'
    end.to raise_error(BrUtilsCommons::Error)
  end
end
