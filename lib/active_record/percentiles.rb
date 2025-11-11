# frozen_string_literal: true

module ActiveRecord
  module Percentiles
    def percentile(column, *percentiles)
      raise ArgumentError, "At least one percentile value is required" if percentiles.empty?
      raise ArgumentError, "Percentile values must be between 0 and 1" unless percentiles.all? { |p| p >= 0 && p <= 1 }

      result = case connection.adapter_name.downcase
      when /postgresql/
        calculate_percentile_postgresql(column, *percentiles)
      when /mysql/
        calculate_percentile_mysql(column, *percentiles)
      when /sqlite/
        calculate_percentile_sqlite(column, *percentiles)
      else
        raise NotImplementedError, "Percentile calculations not supported for #{connection.adapter_name}"
      end

      percentiles.one? ? result.first : result
    end
    alias_method :percentiles, :percentile

    private

    def calculate_percentile_postgresql(column, *percentiles)
      quoted_column = connection.quote_column_name(column)
      percentile_array = percentiles.map { |p| connection.quote(p) }.join(", ")

      sql = <<~SQL
        SELECT PERCENTILE_CONT(ARRAY[#{percentile_array}]) WITHIN GROUP (ORDER BY #{quoted_column})
        FROM (#{to_sql}) AS subquery
      SQL
      result = connection.select_value(sql)

      return [ nil ] * percentiles.size if result.nil?
      result.tr("{}", "").split(",").map(&:to_f)
    end

    def calculate_percentile_mysql(column, *percentiles)
      calculate_percentile_with_window_function(column, percentiles, use_greatest: true)
    end

    def calculate_percentile_sqlite(column, *percentiles)
      calculate_percentile_with_window_function(column, percentiles, use_greatest: false)
    end

    def calculate_percentile_with_window_function(column, percentiles, use_greatest:)
      quoted_column = connection.quote_column_name(column)

      when_clauses = percentiles.map do |p|
        quoted_p = connection.quote(p)
        row_calc = if p == 0.0
          "1"
        elsif use_greatest
          "GREATEST(1, CEIL(#{quoted_p} * total_rows))"
        else
          "MAX(1, CAST(CEIL(#{quoted_p} * total_rows) AS INTEGER))"
        end
        "MAX(CASE WHEN row_num = #{row_calc} THEN #{quoted_column} END) AS p_#{p.to_s.gsub('.', '_')}"
      end.join(", ")

      sql = <<~SQL
        SELECT #{when_clauses}
        FROM (
          SELECT #{quoted_column},
                 ROW_NUMBER() OVER (ORDER BY #{quoted_column}) AS row_num,
                 COUNT(*) OVER () AS total_rows
          FROM (#{to_sql}) AS subquery
          WHERE #{quoted_column} IS NOT NULL
        ) AS ranked
      SQL

      result = connection.select_one(sql)
      percentiles.map do |p|
        result["p_#{p.to_s.gsub('.', '_')}"]
      end
    end
  end
end

ActiveSupport.on_load(:active_record) do
  ActiveRecord::Relation.include ActiveRecord::Percentiles

  ActiveRecord::Base.extend(Module.new do
    delegate :percentile, :percentiles, to: :all
  end)
end
