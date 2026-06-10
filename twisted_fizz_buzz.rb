# frozen_string_literal: true

require_relative 'lib/twisted_fizz_buzz'

TwistedFizzBuzz.new(range: -20..127, divisors: { 5 => 'Fizz', 9 => 'Buzz', 27 => 'Bar' }).generate { |line| puts line }
