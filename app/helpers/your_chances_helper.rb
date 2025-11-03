# frozen_string_literal: true

require "bigdecimal"

module YourChancesHelper
  RATE_UNIT_LABELS = {
    "keys" => "Keys / second",
    "kkeys" => "KKeys / second",
    "mkeys" => "MKeys / second",
    "gkeys" => "GKeys / second",
    "tkeys" => "TKeys / second"
  }.freeze

  def rate_unit_options
    RATE_UNIT_LABELS.map { |value, label| [label, value] }
  end

  def format_large_number(value, precision: 6)
    return "0" if value.nil?

    decimal = to_big_decimal(value)
    return "0" if decimal.zero?

    rounded = decimal.round(precision)
    integer_part, fractional_part = rounded.to_s("F").split(".")
    formatted_integer = integer_part.gsub(/\B(?=(\d{3})+(?!\d))/, ",")
    fractional_part = fractional_part.to_s.sub(/0+\z/, "")

    fractional_part.present? ? "#{formatted_integer}.#{fractional_part}" : formatted_integer
  end

  private

  def to_big_decimal(value)
    return value if value.is_a?(BigDecimal)

    BigDecimal(value.to_s)
  rescue ArgumentError
    BigDecimal("0")
  end
end
