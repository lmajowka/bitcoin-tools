# frozen_string_literal: true

require "bigdecimal"

class YourChancesCalculator
  MULTIPLIERS = {
    "keys" => 1,
    "kkeys" => 1_000,
    "mkeys" => 1_000_000,
    "gkeys" => 1_000_000_000,
    "tkeys" => 1_000_000_000_000
  }.freeze

  SECONDS_PER_DAY = BigDecimal("86400")
  SECONDS_PER_YEAR = BigDecimal("31557600") # 365.25 days
  MONTHS_PER_YEAR = BigDecimal("12")
  CENTURIES_IN_YEAR = BigDecimal("0.01")

  Result = Struct.new(
    :errors,
    :puzzle_number,
    :total_keys,
    :rate_per_second,
    :seconds,
    :days,
    :months,
    :years,
    :centuries,
    keyword_init: true
  )

  def initialize(puzzle_number:, search_rate_value:, search_rate_unit:)
    @puzzle_number = puzzle_number
    @search_rate_value = search_rate_value
    @search_rate_unit = search_rate_unit
  end

  def calculate
    errors = validate
    return Result.new(errors: errors) if errors.any?

    seconds = total_seconds

    Result.new(
      errors: [],
      puzzle_number: puzzle_number_value,
      total_keys: total_keys_value,
      rate_per_second: rate_per_second,
      seconds: seconds,
      days: seconds / SECONDS_PER_DAY,
      years: seconds / SECONDS_PER_YEAR,
      months: (seconds / SECONDS_PER_YEAR) * MONTHS_PER_YEAR,
      centuries: (seconds / SECONDS_PER_YEAR) * CENTURIES_IN_YEAR
    )
  end

  private

  attr_reader :puzzle_number, :search_rate_value, :search_rate_unit

  def validate
    [].tap do |errors|
      errors << "Puzzle number must be between 1 and 160" unless valid_puzzle_number?
      errors << "Search rate must be greater than zero" unless valid_rate_value?
      errors << "Unsupported search rate unit" unless MULTIPLIERS.key?(normalized_unit)
    end
  end

  def valid_puzzle_number?
    puzzle_number_value&.between?(1, 160)
  end

  def valid_rate_value?
    rate_value_decimal&.positive?
  end

  def puzzle_number_value
    @puzzle_number_value ||= begin
      Integer(puzzle_number)
    rescue ArgumentError, TypeError
      nil
    end
  end

  def rate_value_decimal
    @rate_value_decimal ||= begin
      BigDecimal(search_rate_value.to_s)
    rescue ArgumentError, TypeError
      nil
    end
  end

  def normalized_unit
    search_rate_unit.to_s.downcase
  end

  def rate_per_second
    @rate_per_second ||= rate_value_decimal * BigDecimal(MULTIPLIERS.fetch(normalized_unit).to_s)
  end

  def total_keys_value
    @total_keys_value ||= 2**(puzzle_number_value - 1)
  end

  def total_seconds
    BigDecimal(total_keys_value.to_s) / rate_per_second
  end
end
