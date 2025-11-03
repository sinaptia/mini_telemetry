module MiniTelemetry
  module Sortable
    extend ActiveSupport::Concern

    included do
      helper_method :sort_column, :sort_direction
    end

    private

    def default_sort_column
      raise NotImplementedError
    end

    def default_sort_direction
      "desc"
    end

    def virtual_sort_columns
      []
    end

    def sort_column
      klass = "MiniTelemetry::#{controller_name.singularize.classify}".constantize
      allowed_columns = klass.column_names + virtual_sort_columns
      allowed_columns.include?(params[:sort]) ? params[:sort] : default_sort_column
    end

    def sort_direction
      %w[asc desc].include?(params[:direction]) ? params[:direction] : default_sort_direction
    end

    def sort_param
      { sort: sort_column, direction: sort_direction }
    end
  end
end
