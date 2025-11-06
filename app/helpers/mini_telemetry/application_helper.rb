module MiniTelemetry
  module ApplicationHelper
    def error_rate(value)
      number_to_percentage value
    end

    def impact_score(value)
      value.round 2
    end

    def p50_duration(value)
      number_to_human value, units: { unit: "ms" }
    end
    alias_method :p95_duration, :p50_duration
    alias_method :p99_duration, :p50_duration

    def slow?(value)
      if value
        content_tag(:span, class: "tag is-danger") { "Slow" }
      end
    end

    def sort_link(column, title)
      direction = (column.to_s == sort_column && sort_direction == "asc") ? "desc" : "asc"

      link_to({ sort: column, direction: direction, **filter_param }, class: "is-flex") do
        concat content_tag :span, title, class: "mr-2"

        if column.to_s == sort_column
          concat image_tag("chevron-#{(sort_direction == "asc") ? "up" : "down"}.svg", style: "width: 20px;")
        end
      end
    end

    def throughput(value)
      value
    end
  end
end
