module MiniTelemetry
  module JsonPagination
    private

    def json_pagination(page)
      {
        current_page: page.index,
        total_pages: page.pages_count,
        total_count: page.total_count,
        per_page: page.page_size,
        next_page: page.last? ? nil : page.next_index,
        previous_page: page.first? ? nil : page.previous_index
      }
    end
  end
end
