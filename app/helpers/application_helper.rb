# View helpers: methods available inside every .html.erb template.
module ApplicationHelper
  # Formats a reading with its unit, or a dash when the value is missing (nil).
  #   reading(23.456, "°C")          # => "23.5 °C"
  #   reading(nil, "mm")             # => "–"
  #   reading(71, "%", precision: 0) # => "71 %"
  def reading(value, unit, precision: 1)
    return "–" if value.nil?

    "#{number_with_precision(value, precision: precision)} #{unit}"
  end

  # CSS class for a table row, so past days, today and future days look different.
  def day_class(date, today)
    if date < today then "past"
    elsif date == today then "today"
    else "future"
    end
  end
end
