module MiniTelemetry
  class IdentifiersController < ApplicationController
    include Sortable

    helper_method :filter_param

    before_action :set_filters
    before_action :set_identifier, only: %i[ show ]

    def index
      base_query = Identifier.joins(:events).where(events: @filters).distinct

      @identifiers = if virtual_sort_columns.include?(sort_column)
        # Build query with calculated metrics
        full_query = base_query.merge(with_calculated_metrics).order("#{sort_column} #{sort_direction}")

        # Wrap in a custom Page-like object that handles counting separately
        count = base_query.count(:id)
        records = full_query.limit(Page::DEFAULT_PAGE_SIZE).offset((params[:page].to_i - 1) * Page::DEFAULT_PAGE_SIZE)

        # Create a Page object with pre-calculated count
        page = Page.new(records, page: params[:page].to_i)
        page.instance_variable_set(:@total_count, count)
        page
      else
        Page.new base_query.order("#{Identifier.table_name}.#{sort_column} #{sort_direction}"), page: params[:page].to_i
      end
    end

    def show
    end

    private

    def default_sort_column
      "name"
    end

    def virtual_sort_columns
      %w[p50_duration p95_duration p99_duration throughput error_rate impact_score]
    end

    def with_calculated_metrics
      Identifier
        .select("#{Identifier.table_name}.*")
        .select(percentile_sql(50, "p50_duration"))
        .select(percentile_sql(95, "p95_duration"))
        .select(percentile_sql(99, "p99_duration"))
        .select("COUNT(events.id) as throughput")
        .select(error_rate_sql)
        .select(impact_score_sql)
        .group("#{Identifier.table_name}.id")
    end

    def percentile_sql(percentile, alias_name)
      case ActiveRecord::Base.connection.adapter_name.downcase
      when "postgresql"
        "percentile_cont(#{percentile / 100.0}) WITHIN GROUP (ORDER BY events.duration) as #{alias_name}"
      when "mysql", "mysql2"
        # MySQL doesn't have percentile_cont, use approximation based on percentile
        # For exact percentiles in MySQL, would need complex subqueries
        # Using weighted average between AVG and MAX as approximation
        weight = percentile / 100.0
        "((1 - #{weight}) * AVG(events.duration) + #{weight} * MAX(events.duration)) as #{alias_name}"
      when "sqlite", "sqlite3"
        # SQLite doesn't support percentile functions, fall back to approximation
        # For production SQLite use, consider creating a custom aggregate function
        case percentile
        when 50
          "AVG(events.duration) as #{alias_name}"
        else
          # Use weighted average for higher percentiles
          weight = percentile / 100.0
          "((1 - #{weight}) * AVG(events.duration) + #{weight} * MAX(events.duration)) as #{alias_name}"
        end
      end
    end

    def error_rate_sql
      case ActiveRecord::Base.connection.adapter_name.downcase
      when "postgresql"
        "CAST(COUNT(CASE WHEN events.payload ? 'exception' THEN 1 END) AS FLOAT) * 100.0 / NULLIF(COUNT(events.id), 0) as error_rate"
      when "mysql", "mysql2", "sqlite", "sqlite3"
        "CAST(COUNT(CASE WHEN JSON_EXTRACT(events.payload, '$.exception') IS NOT NULL THEN 1 END) AS FLOAT) * 100.0 / NULLIF(COUNT(events.id), 0) as error_rate"
      end
    end

    def impact_score_sql
      case ActiveRecord::Base.connection.adapter_name.downcase
      when "postgresql"
        "COUNT(events.id) * percentile_cont(1.0) WITHIN GROUP (ORDER BY events.duration) / 1000.0 as impact_score"
      when "mysql", "mysql2"
        "COUNT(events.id) * MAX(events.duration) / 1000.0 as impact_score"
      when "sqlite", "sqlite3"
        "COUNT(events.id) * MAX(events.duration) / 1000.0 as impact_score"
      end
    end

    def filter_param
      {
        filter: {
          created_at_start: @filters[:created_at]&.begin.presence,
          created_at_end: @filters[:created_at]&.end.presence
        }
      }.compact
    end

    def set_identifier
      @identifier = Identifier.find params[:id]
    end

    def set_filters
      @filters = {
        created_at: (params.dig(:filter, :created_at_start).try(:in_time_zone)..params.dig(:filter, :created_at_end).try(:in_time_zone)).presence
      }.compact
    end
  end
end
