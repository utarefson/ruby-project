# frozen_string_literal: true

require_relative 'lib/twisted_fizz_buzz'

TwistedFizzBuzz.new.generate { |line| puts line }
