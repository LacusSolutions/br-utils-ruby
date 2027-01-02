# frozen_string_literal: true

require 'spec_helper'

RSpec.describe CpfFmt::CpfFormatterTypeError do
  before do
    stub_const('CpfFmt::TestTypeError', Class.new(described_class))
  end

  subject(:error) { CpfFmt::TestTypeError.new(123, 'integer number', 'string', 'some error') }

  it 'is a TypeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(TypeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::CpfUtilsTypeError)
      expect(error).to be_a(described_class)
      expect(error).to be_a(BrUtilsCommons::Error)
      expect(error.message).to eq('some error')
    end
  end
end

RSpec.describe CpfFmt::CpfFormatterInputTypeError do
  subject(:error) { described_class.new(123, 'string') }

  it 'is a TypeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(TypeError)
      expect(error).to be_a(CpfFmt::CpfFormatterTypeError)
      expect(error).to be_a(BrUtilsCommons::CpfUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'exposes the aliased class name' do
    expect(error.class.name).to eq('BrUtilsCommons::CpfFormatterInputTypeError')
  end

  it 'sets actual_input' do
    expect(error.actual_input).to eq(123)
  end

  it 'sets actual_type' do
    expect(error.actual_type).to eq('integer number')
  end

  it 'sets expected_type' do
    expect(described_class.new(123, 'string or string[]').expected_type)
      .to eq('string or string[]')
  end

  it 'builds a descriptive message' do
    expect(described_class.new(123, 'string[]').message)
      .to eq('CPF input must be of type string[]. Got integer number.')
  end
end

RSpec.describe CpfFmt::CpfFormatterOptionsTypeError do
  subject(:error) { described_class.new('hidden_key', 123, 'string') }

  it 'is a TypeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(TypeError)
      expect(error).to be_a(CpfFmt::CpfFormatterTypeError)
      expect(error).to be_a(BrUtilsCommons::CpfUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'exposes the aliased class name' do
    expect(error.class.name).to eq('BrUtilsCommons::CpfFormatterOptionsTypeError')
  end

  it 'sets option_name' do
    expect(error.option_name).to eq('hidden_key')
  end

  it 'sets actual_input' do
    expect(error.actual_input).to eq(123)
  end

  it 'sets actual_type' do
    expect(error.actual_type).to eq('integer number')
  end

  it 'sets expected_type' do
    expect(error.expected_type).to eq('string')
  end

  it 'builds a descriptive message' do
    expect(error.message).to eq(
      'CPF formatting option "hidden_key" must be of type string. Got integer number.'
    )
  end
end

RSpec.describe CpfFmt::CpfFormatterInvalidArgumentCombinationException do
  subject(:error) { described_class.new('invalid combination') }

  it 'is an ArgumentError under BrUtilsArgumentError' do
    aggregate_failures do
      expect(error).to be_a(ArgumentError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsArgumentError)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'is not a domain error' do
    expect(error).not_to be_a(BrUtilsCommons::BrUtilsException)
  end
end

RSpec.describe CpfFmt::CpfFormatterException do
  before do
    stub_const('CpfFmt::TestDomainError', Class.new(described_class))
  end

  subject(:error) { CpfFmt::TestDomainError.new('some error') }

  it 'is a RangeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(RangeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsException)
      expect(error).to be_a(BrUtilsCommons::CpfUtilsException)
      expect(error).to be_a(described_class)
      expect(error).to be_a(BrUtilsCommons::Error)
      expect(error.message).to eq('some error')
    end
  end
end

RSpec.describe CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException do
  subject(:error) { described_class.new('hidden_start', 20, 0, 10) }

  it 'is a RangeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(RangeError)
      expect(error).to be_a(CpfFmt::CpfFormatterException)
      expect(error).to be_a(BrUtilsCommons::CpfUtilsException)
      expect(error).to be_a(BrUtilsCommons::BrUtilsException)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'exposes the aliased class name' do
    expect(error.class.name).to eq('BrUtilsCommons::CpfFormatterOptionsHiddenRangeInvalidException')
  end

  it 'sets option_name' do
    expect(error.option_name).to eq('hidden_start')
  end

  it 'sets actual_input' do
    expect(error.actual_input).to eq(20)
  end

  it 'sets min_expected_value' do
    expect(error.min_expected_value).to eq(0)
  end

  it 'sets max_expected_value' do
    expect(error.max_expected_value).to eq(10)
  end

  it 'builds a descriptive message' do
    expect(error.message).to eq(
      'CPF formatting option "hidden_start" must be an integer between 0 and 10. Got 20.'
    )
  end
end

RSpec.describe CpfFmt::CpfFormatterInputLengthException do
  subject(:error) { described_class.new('1.2.3.4.5', '12345', 11) }

  it 'is a RangeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(RangeError)
      expect(error).to be_a(CpfFmt::CpfFormatterException)
      expect(error).to be_a(BrUtilsCommons::CpfUtilsException)
      expect(error).to be_a(BrUtilsCommons::BrUtilsException)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'exposes the aliased class name' do
    expect(error.class.name).to eq('BrUtilsCommons::CpfFormatterInputLengthException')
  end

  it 'sets actual_input' do
    expect(error.actual_input).to eq('1.2.3.4.5')
  end

  it 'sets evaluated_input' do
    expect(error.evaluated_input).to eq('12345')
  end

  it 'sets expected_length' do
    expect(error.expected_length).to eq(11)
  end

  it 'builds a descriptive message' do
    expect(error.message).to eq(
      'CPF input "1.2.3.4.5" does not contain 11 digits. Got 5 in "12345".'
    )
  end

  it 'summarizes sequence input without serializing contents' do
    sequence_error = described_class.new(%w[123 45], '12345', 11)

    aggregate_failures do
      expect(sequence_error.actual_input).to eq(%w[123 45])
      expect(sequence_error.message).to eq(
        'CPF input sequence[2] does not contain 11 digits. Got 5 in "12345".'
      )
    end
  end
end

RSpec.describe CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException do
  subject(:error) do
    described_class.new('dot_key', 'å', %w[å ë ï ö])
  end

  it 'is a RangeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(RangeError)
      expect(error).to be_a(CpfFmt::CpfFormatterException)
      expect(error).to be_a(BrUtilsCommons::CpfUtilsException)
      expect(error).to be_a(BrUtilsCommons::BrUtilsException)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'exposes the aliased class name' do
    expect(error.class.name).to eq('BrUtilsCommons::CpfFormatterOptionsForbiddenKeyCharacterException')
  end

  it 'sets option_name' do
    expect(described_class.new('hidden_key', 'x', ['x']).option_name).to eq('hidden_key')
  end

  it 'sets actual_input' do
    expect(described_class.new('dash_key', '/', ['/']).actual_input).to eq('/')
  end

  it 'sets forbidden_characters' do
    expect(described_class.new('dash_key', 'å', %w[å ë ï ö]).forbidden_characters)
      .to eq(%w[å ë ï ö])
  end

  it 'builds a descriptive message' do
    expect(error.message).to eq(
      'Value "å" for CPF formatting option "dot_key" contains disallowed characters ("å", "ë", "ï", "ö").'
    )
  end
end

RSpec.describe 'CpfFmt error namespace' do
  it 'removes the package-specific Error marker' do
    expect(CpfFmt.const_defined?(:Error)).to be(false)
  end

  it 're-exports shared marker for cross-package rescue' do
    expect { raise CpfFmt::CpfFormatterInputTypeError.new(1, 'string') }
      .to raise_error(BrUtilsCommons::Error)
  end
end
