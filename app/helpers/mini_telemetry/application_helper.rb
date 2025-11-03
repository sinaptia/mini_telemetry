module MiniTelemetry
  module ApplicationHelper
    def sort_link(column, title)
      direction = (column.to_s == sort_column && sort_direction == "asc") ? "desc" : "asc"

      link_to({ sort: column, direction: direction, **filter_param }, { class: "is-flex" }) do
        concat content_tag :span, title, class: "mr-2"

        if column.to_s == sort_column
          concat image_tag("chevron-#{(sort_direction == "asc") ? "up" : "down"}.svg", style: "width: 20px;")
        end
      end
    end
  end
end
