# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BrUtils::BrUtilsException do
  it 'is the shared RangeError root alias' do
    aggregate_failures do
      expect(described_class).to equal(BrUtilsCommons::BrUtilsException)
      expect(described_class < RangeError).to be(true)
    end
  end
end

RSpec.describe BrUtils::BrUtilsTypeError do
  it 'is the shared TypeError root alias' do
    aggregate_failures do
      expect(described_class).to equal(BrUtilsCommons::BrUtilsTypeError)
      expect(described_class < TypeError).to be(true)
    end
  end
end

RSpec.describe BrUtils::BrUtilsArgumentError do
  it 'is the shared ArgumentError root alias' do
    aggregate_failures do
      expect(described_class).to equal(BrUtilsCommons::BrUtilsArgumentError)
      expect(described_class < ArgumentError).to be(true)
    end
  end
end

RSpec.describe BrUtils::BrUtilsTypeMismatchError do
  subject(:error) { described_class.new('not-a-hash') }

  it 'is a TypeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(TypeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsTypeError)
      expect(error).to be_a(BrUtils::BrUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'exposes type attributes and preserves the legacy message wording' do
    aggregate_failures do
      expect(error.actual_input).to eq('not-a-hash')
      expect(error.actual_type).to eq('String')
      expect(error.expected_type).to eq('Hash')
      expect(error.message).to eq('BrUtils settings must be a Hash. Got String.')
    end
  end

  it 'uses the actual Ruby class name in the message' do
    aggregate_failures do
      expect(described_class.new([]).message).to eq('BrUtils settings must be a Hash. Got Array.')
      expect(described_class.new(false).message).to eq('BrUtils settings must be a Hash. Got FalseClass.')
    end
  end

  it 'uses expected_type in the message and attribute' do
    custom_error = described_class.new('x', 'Set')

    aggregate_failures do
      expect(custom_error.expected_type).to eq('Set')
      expect(custom_error.message).to eq('BrUtils settings must be a Set. Got String.')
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
      expect(error).to be_a(BrUtils::BrUtilsArgumentError)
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
