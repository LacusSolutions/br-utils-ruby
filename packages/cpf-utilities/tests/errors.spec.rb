# frozen_string_literal: true

require 'spec_helper'

RSpec.describe CpfUtils::CpfUtilsException do
  it 'is an abstract RangeError alias for CPF utilities' do
    aggregate_failures do
      expect(described_class).to equal(BrUtilsCommons::CpfUtilsException)
      expect(described_class < RangeError).to be(true)
      expect(described_class < BrUtilsCommons::BrUtilsException).to be(true)
    end
  end
end

RSpec.describe CpfUtils::CpfUtilsTypeError do
  it 'is an abstract TypeError alias for CPF utilities' do
    aggregate_failures do
      expect(described_class).to equal(BrUtilsCommons::CpfUtilsTypeError)
      expect(described_class < TypeError).to be(true)
      expect(described_class < BrUtilsCommons::BrUtilsTypeError).to be(true)
    end
  end
end

RSpec.describe CpfUtils::CpfUtilsTypeMismatchError do
  subject(:error) { described_class.new('not-a-hash') }

  it 'is a TypeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(TypeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::CpfUtilsTypeError)
      expect(error).to be_a(CpfUtils::CpfUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'exposes type attributes and preserves the legacy message wording' do
    aggregate_failures do
      expect(error.actual_input).to eq('not-a-hash')
      expect(error.actual_type).to eq('String')
      expect(error.expected_type).to eq('Hash')
      expect(error.message).to eq('CpfUtils settings must be a Hash. Got String.')
    end
  end

  it 'uses the actual Ruby class name in the message' do
    aggregate_failures do
      expect(described_class.new([]).message).to eq('CpfUtils settings must be a Hash. Got Array.')
      expect(described_class.new(false).message).to eq('CpfUtils settings must be a Hash. Got FalseClass.')
    end
  end

  it 'uses expected_type in the message and attribute' do
    custom_error = described_class.new('x', 'Set')

    aggregate_failures do
      expect(custom_error.expected_type).to eq('Set')
      expect(custom_error.message).to eq('CpfUtils settings must be a Set. Got String.')
    end
  end

  it 'is the same class object as the commons definition' do
    expect(described_class).to equal(BrUtilsCommons::CpfUtilsTypeMismatchError)
  end
end

RSpec.describe CpfUtils::CpfUtilsInvalidArgumentCombinationException do
  subject(:error) { described_class.new('invalid combination') }

  it 'is an ArgumentError under BrUtilsArgumentError' do
    aggregate_failures do
      expect(error).to be_a(ArgumentError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsArgumentError)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'is the same class object as the commons definition' do
    expect(described_class).to equal(BrUtilsCommons::CpfUtilsInvalidArgumentCombinationException)
  end
end

RSpec.describe 'CpfUtils error namespace' do
  it 'removes the package-specific Error marker' do
    expect(CpfUtils.const_defined?(:Error)).to be(false)
  end

  it 'removes removed error shortcut aliases' do
    aggregate_failures do
      expect(CpfUtils.const_defined?(:CpfFormatterError)).to be(false)
      expect(CpfUtils.const_defined?(:CpfGeneratorError)).to be(false)
      expect(CpfUtils.const_defined?(:CpfValidatorError)).to be(false)
    end
  end

  it 'allows cross-package rescue through BrUtilsCommons::Error' do
    expect do
      raise CpfUtils::CpfUtilsTypeMismatchError, 'not-a-hash'
    end.to raise_error(BrUtilsCommons::Error)
  end
end
