# frozen_string_literal: true

require 'spec_helper'

RSpec.describe CpfDV do
  context 'when inspecting constants' do
    it 'exposes CPF_MIN_LENGTH as 9' do
      expect(described_class::CPF_MIN_LENGTH).to eq(9)
    end

    it 'exposes CPF_MAX_LENGTH as 11' do
      expect(described_class::CPF_MAX_LENGTH).to eq(11)
    end
  end

  context 'when inspecting public constants' do
    it 'defines CpfCheckDigits' do
      expect(described_class.const_defined?(:CpfCheckDigits)).to be(true)
    end

    it 'does not define the removed Error marker' do
      expect(described_class.const_defined?(:Error)).to be(false)
    end

    it 'aliases CpfCheckDigitsException' do
      expect(described_class.const_defined?(:CpfCheckDigitsException)).to be(true)
    end

    it 'aliases CpfCheckDigitsTypeError' do
      expect(described_class.const_defined?(:CpfCheckDigitsTypeError)).to be(true)
    end

    it 'aliases CpfCheckDigitsInputTypeError' do
      expect(described_class.const_defined?(:CpfCheckDigitsInputTypeError)).to be(true)
    end

    it 'aliases CpfCheckDigitsInputLengthException' do
      expect(described_class.const_defined?(:CpfCheckDigitsInputLengthException)).to be(true)
    end

    it 'aliases CpfCheckDigitsInputInvalidException' do
      expect(described_class.const_defined?(:CpfCheckDigitsInputInvalidException)).to be(true)
    end
  end

  context 'when inspecting public types' do
    it 'exposes an instantiable CpfCheckDigits' do
      instance = described_class::CpfCheckDigits.new('123456789')

      aggregate_failures do
        expect(instance).to be_a(described_class::CpfCheckDigits)
        expect(instance.first).to eq('0')
        expect(instance.second).to eq('9')
        expect(instance.cpf).to eq('12345678909')
      end
    end

    it 'exposes CpfCheckDigitsInputTypeError as a TypeError' do
      expect(described_class::CpfCheckDigitsInputTypeError < TypeError).to be(true)
    end

    it 'exposes instantiable CpfCheckDigitsInputTypeError' do
      instance = described_class::CpfCheckDigitsInputTypeError.new(123, 'string')

      aggregate_failures do
        expect(instance.actual_input).to eq(123)
        expect(instance).to be_a(BrUtilsCommons::Error)
        expect(instance).to be_a(BrUtilsCommons::BrUtilsTypeError)
        expect(instance.message).to eq(
          'CPF input must be of type string. Got integer number.'
        )
      end
    end

    it 'exposes CpfCheckDigitsException as a RangeError' do
      expect(described_class::CpfCheckDigitsException < RangeError).to be(true)
    end

    it 'exposes instantiable CpfCheckDigitsInputLengthException' do
      instance = described_class::CpfCheckDigitsInputLengthException.new('x', '1', 9, 11)

      aggregate_failures do
        expect(instance.min_expected_length).to eq(9)
        expect(instance.max_expected_length).to eq(11)
        expect(instance).to be_a(described_class::CpfCheckDigitsException)
        expect(instance).to be_a(BrUtilsCommons::BrUtilsException)
        expect(instance).to be_a(BrUtilsCommons::Error)
      end
    end

    it 'exposes instantiable CpfCheckDigitsInputInvalidException' do
      instance = described_class::CpfCheckDigitsInputInvalidException.new(
        '123',
        'some reason'
      )

      aggregate_failures do
        expect(instance.actual_input).to eq('123')
        expect(instance.reason).to eq('some reason')
        expect(instance).to be_a(described_class::CpfCheckDigitsException)
        expect(instance).to be_a(RangeError)
        expect(instance).to be_a(BrUtilsCommons::Error)
        expect(instance.message).to eq('CPF input "123" is invalid. some reason')
      end
    end
  end
end
