# frozen_string_literal: true

require 'net/http'
require 'json'
require 'timeout'

class TwistedFizzBuzz
  class ApiError < StandardError; end

  API_URL = 'https://smartvault-interview-webapi-1-0-0.onrender.com/word'
  DIVISORS_TO_FETCH = 3

  def initialize(range: Range.new(1, 100), array_nums: [], divisors: {}, use_random_divisors: false)
    @range = range
    @array_nums = array_nums
    @divisors = divisors.empty? ? { 3 => 'Fizz', 5 => 'Buzz' } : divisors

    get_random_divisors if use_random_divisors

    validate_divisors
    validate_array_nums
  end

  def generate(&block)
    return enum_for(:generate) unless block_given?

    numbers = @array_nums.empty? ? check_order_range(@range) : @array_nums
    numbers.each { |n| block.call(token_for(n)) }
    nil
  end

  private

  def check_order_range(range)
    if range.begin <= range.end
      range
    else
      range.begin.downto(range.end)
    end
  end

  def token_for(num)
    word = ''

    @divisors.each do |divisor, token|
      word += token if (num % divisor).zero?
    end

    word.empty? ? num.to_s : word
  end

  def get_random_divisors
    @divisors = {}

    DIVISORS_TO_FETCH.times do
      word = fetch_word
      @divisors[word['number']] = word['word'].capitalize
    end
  end

  def fetch_word
    body = Net::HTTP.get(URI(API_URL))
    data = JSON.parse(body)

    number = data['number']
    word = data['word']

    unless number.is_a?(Integer) && word.is_a?(String) && !word.strip.empty?
      raise ApiError, "Unexpected API response: #{body.inspect}"
    end

    data
  rescue SocketError, SystemCallError, Timeout::Error, IOError => e
    raise ApiError, "Could not reach the token API: #{e.message}"
  rescue JSON::ParserError => e
    raise ApiError, "Invalid JSON returned by the token API: #{e.message}"
  end

  def validate_divisors
    @divisors.each_key do |d|
      next if d.is_a?(Integer) && d.positive?

      raise ArgumentError, 'Divisor must be an integer > 0'
    end
  end

  def validate_array_nums
    raise ArgumentError, 'array_nums must be an Array of integers' unless @array_nums.is_a?(Array)

    return if @array_nums.all?(Integer)

    raise ArgumentError, 'array_nums must contain only integers'
  end
end
