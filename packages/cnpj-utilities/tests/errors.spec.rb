# frozen_string_literal: true

require 'spec_helper'

RSpec.describe CnpjUtils::CnpjUtilsTypeError do
  it 'is an abstract TypeError alias for CNPJ utilities' do
    aggregate_failures do
      expect(described_class).to equal(BrUtilsCommons::CnpjUtilsTypeError)
      expect(described_class < TypeError).to be(true)
      expect(described_class < BrUtilsCommons::BrUtilsTypeError).to be(true)
    end
  end
end

RSpec.describe CnpjUtils::CnpjUtilsTypeMismatchError do
  subject(:error) { described_class.new('not-a-hash') }

  it 'is a TypeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(TypeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::CnpjUtilsTypeError)
      expect(error).to be_a(CnpjUtils::CnpjUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'exposes type attributes and preserves the message wording' do
    aggregate_failures do
      expect(error.actual_input).to eq('not-a-hash')
      expect(error.actual_type).to eq('string')
      expect(error.expected_type).to eq('hash')
      expect(error.message).to eq('CnpjUtils settings must be a Hash. Got string.')
    end
  end

  it 'is the same class object as the commons definition' do
    expect(described_class).to equal(BrUtilsCommons::CnpjUtilsTypeMismatchError)
  end
end

RSpec.describe CnpjUtils::CnpjUtilsInvalidArgumentCombinationException do
  subject(:error) { described_class.new('invalid combination') }

  it 'is an ArgumentError under BrUtilsArgumentError' do
    aggregate_failures do
      expect(error).to be_a(ArgumentError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsArgumentError)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'is the same class object as the commons definition' do
    expect(described_class).to equal(BrUtilsCommons::CnpjUtilsInvalidArgumentCombinationException)
  end
end

RSpec.describe 'CnpjUtils error namespace' do
  it 'removes the package-specific Error marker' do
    expect(CnpjUtils.const_defined?(:Error)).to be(false)
  end

  it 'removes removed error shortcut aliases' do
    aggregate_failures do
      expect(CnpjUtils.const_defined?(:CnpjFormatterError)).to be(false)
      expect(CnpjUtils.const_defined?(:CnpjGeneratorError)).to be(false)
      expect(CnpjUtils.const_defined?(:CnpjValidatorError)).to be(false)
    end
  end

  it 'allows cross-package rescue through BrUtilsCommons::Error' do
    expect do
      raise CnpjUtils::CnpjUtilsTypeMismatchError, 'not-a-hash'
    end.to raise_error(BrUtilsCommons::Error)
  end
end
