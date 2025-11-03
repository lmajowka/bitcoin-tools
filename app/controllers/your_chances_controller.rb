class YourChancesController < ApplicationController
  def show
    assign_form_values

    calculator = YourChancesCalculator.new(
      puzzle_number: @puzzle_number,
      search_rate_value: @search_rate_value,
      search_rate_unit: @search_rate_unit
    )

    @result = calculator.calculate
    @submitted = submitted_form?
  end

  private

  def assign_form_values
    @puzzle_number = param_value(:puzzle_number, default_puzzle_number)
    @search_rate_value = param_value(:search_rate_value, default_search_rate_value)
    @search_rate_unit = param_value(:search_rate_unit, default_search_rate_unit).downcase
  end

  def param_value(key, default)
    value = params[key]
    value.present? ? value : default
  end

  def submitted_form?
    params.key?(:puzzle_number) || params.key?(:search_rate_value) || params.key?(:search_rate_unit)
  end

  def default_puzzle_number
    "66"
  end

  def default_search_rate_value
    "1"
  end

  def default_search_rate_unit
    "gkeys"
  end
end
