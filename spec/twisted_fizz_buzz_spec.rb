# frozen_string_literal: true

require 'spec_helper'

RSpec.describe TwistedFizzBuzz do
  describe 'Generate standard Fizz Buzz challenge' do
    it 'on range 1..100 with 3 == Fizz, 5 == Buzz ' do
      output = described_class.new.generate.to_a

      output_test = (1..100).map do |n|
        word = ''
        word += 'Fizz' if (n % 3).zero?
        word += 'Buzz' if (n % 5).zero?
        word.empty? ? n.to_s : word
      end

      expect(output).to eq(output_test)
    end

    it "returns 'Fizz' for multiples of 3" do
      expect(described_class.new(range: 3..3).generate.to_a).to eq(['Fizz'])
    end

    it "returns 'Buzz' for multiples of 5" do
      expect(described_class.new(range: 5..5).generate.to_a).to eq(['Buzz'])
    end

    it "returns 'FizzBuzz' for multiples of both 3 and 5" do
      expect(described_class.new(range: 15..15).generate.to_a).to eq(['FizzBuzz'])
    end

    it 'returns the original number as a string when no multiple is found' do
      expect(described_class.new(range: 1..2).generate.to_a).to eq(%w[1 2])
    end
  end

  describe 'Generate custom Fizz Buzz challenge' do
    it 'works fine with negative numbers' do
      expect(described_class.new(range: -3..0).generate.to_a).to eq(['Fizz', '-2', '-1', 'FizzBuzz'])
    end
  end

  describe 'Generate Fizz Buzz challenge with specific array of numbers' do
    it 'generate the Fizz Buzz only for the numbers in array' do
      output = described_class.new(array_nums: [1, 3, 5, 15]).generate.to_a
      expect(output).to eq(%w[1 Fizz Buzz FizzBuzz])
    end

    it 'ignore range when specific array is informed' do
      output = described_class.new(range: 1..100, array_nums: [7]).generate.to_a
      expect(output).to eq(['7'])
    end

    it 'raises ArgumentError when array_nums contains a non-integer' do
      expect do
        described_class.new(array_nums: [1, '2', 3])
      end.to raise_error(ArgumentError, 'array_nums must contain only integers')
    end

    it 'raises ArgumentError when array_nums is not an Array' do
      expect do
        described_class.new(array_nums: nil)
      end.to raise_error(ArgumentError, 'array_nums must be an Array of integers')
    end
  end

  describe 'Generate with custom divisors' do
    it 'using custom divisors on new class instance' do
      output = described_class.new(
        range: 1..45,
        divisors: { 5 => 'Fizz', 9 => 'Buzz', 27 => 'Bar' }
      ).generate.to_a

      expect(output[4]).to eq('Fizz')
      expect(output[8]).to eq('Buzz')
      expect(output[26]).to eq('BuzzBar')
      expect(output[44]).to eq('FizzBuzz')
    end
  end

  describe 'Streaming via block' do
    it 'yields each token to the block and returns nil instead of an array' do
      collected = []
      result = described_class.new(range: 1..5).generate { |token| collected << token }

      expect(collected).to eq(%w[1 2 Fizz 4 Buzz])
      expect(result).to be_nil
    end
  end

  describe 'Improved Memory usage for long ranges' do
    it 'possible to get a block of yet processed numbers' do
      enumerator = described_class.new(range: 1..4_000_000_000).generate

      result = Timeout.timeout(5) { enumerator.first(5) }

      expect(result).to eq(%w[1 2 Fizz 4 Buzz])
    end

    it 'returns an Enumerator' do
      expect(described_class.new(range: 1..4_000_000_000).generate).to be_a(Enumerator)
    end
  end

  describe 'Generate divisors with external api data' do
    it 'get divisors and words from external_api' do
      words = [
        { 'number' => 2, 'word' => 'foo' }.to_json,
        { 'number' => 4, 'word' => 'bar' }.to_json,
        { 'number' => 7, 'word' => 'baz' }.to_json
      ]
      allow(Net::HTTP).to receive(:get).and_return(*words)

      output = described_class.new(range: 1..8, use_random_divisors: true).generate.to_a

      expect(Net::HTTP).to have_received(:get).exactly(3).times

      expect(output).to eq(
        %w[1 Foo 3 FooBar 5 Foo Baz FooBar]
      )
    end
  end

  describe 'Validating when divisor equals zero' do
    it 'raises ArgumentError instead of ZeroDivisionError for a zero divisor passed in' do
      expect do
        described_class.new(divisors: { 0 => 'Zero' })
      end.to raise_error(ArgumentError, 'Divisor must be an integer > 0')
    end

    it 'raises ArgumentError for a negative divisor' do
      expect do
        described_class.new(divisors: { -3 => 'Fizz' })
      end.to raise_error(ArgumentError, 'Divisor must be an integer > 0')
    end

    it 'rescue error on divisor equals zero' do
      raised = nil

      begin
        described_class.new(divisors: { 0 => 'Zero' }).generate
      rescue StandardError => e
        raised = e
      end

      expect(raised).to be_a(ArgumentError)
    end

    it 'rejects a zero divisor returned by the external API' do
      words = [
        { 'number' => 2, 'word' => 'foo' }.to_json,
        { 'number' => 0, 'word' => 'bar' }.to_json,
        { 'number' => 7, 'word' => 'baz' }.to_json
      ]
      allow(Net::HTTP).to receive(:get).and_return(*words)

      expect do
        described_class.new(use_random_divisors: true).generate.to_a
      end.to raise_error(ArgumentError, 'Divisor must be an integer > 0')
    end
  end

  describe 'Error handling on the external API call' do
    it 'show specific message for network error' do
      allow(Net::HTTP).to receive(:get).and_raise(SocketError.new('getaddrinfo: nodename nor servname provided'))

      expect do
        described_class.new(use_random_divisors: true).generate.to_a
      end.to raise_error(TwistedFizzBuzz::ApiError, /Could not reach the token API/)
    end

    it 'show specific message for connection error' do
      allow(Net::HTTP).to receive(:get).and_raise(Errno::ECONNREFUSED.new)

      expect do
        described_class.new(use_random_divisors: true).generate.to_a
      end.to raise_error(TwistedFizzBuzz::ApiError, /Could not reach the token API/)
    end

    it 'show specific message for timeout error' do
      allow(Net::HTTP).to receive(:get).and_raise(Timeout::Error.new('execution expired'))

      expect do
        described_class.new(use_random_divisors: true).generate.to_a
      end.to raise_error(TwistedFizzBuzz::ApiError, /Could not reach the token API/)
    end

    it 'handle json return error' do
      allow(Net::HTTP).to receive(:get).and_return('<html>502 Bad Gateway</html>')

      expect do
        described_class.new(use_random_divisors: true).generate.to_a
      end.to raise_error(TwistedFizzBuzz::ApiError, /Invalid JSON returned by the token API/)
    end

    it 'raise error when missing the expected keys' do
      allow(Net::HTTP).to receive(:get).and_return({ 'foo' => 'bar' }.to_json)

      expect do
        described_class.new(use_random_divisors: true).generate.to_a
      end.to raise_error(TwistedFizzBuzz::ApiError, /Unexpected API response/)
    end

    it 'raise error when when number is not an integer' do
      allow(Net::HTTP).to receive(:get).and_return({ 'number' => '3', 'word' => 'fizz' }.to_json)

      expect do
        described_class.new(use_random_divisors: true).generate.to_a
      end.to raise_error(TwistedFizzBuzz::ApiError, /Unexpected API response/)
    end

    it 'raise error when a response word is blank' do
      allow(Net::HTTP).to receive(:get).and_return({ 'number' => 3, 'word' => '  ' }.to_json)

      expect do
        described_class.new(use_random_divisors: true).generate.to_a
      end.to raise_error(TwistedFizzBuzz::ApiError, /Unexpected API response/)
    end
  end
end
