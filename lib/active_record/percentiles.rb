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
      # MySQL 8.0+ - Use optimized CTE approach
      # Avoids COUNT(*) OVER() overhead by calculating count once
      calculate_percentile_with_cte(column, percentiles, use_greatest: true)
    end

    def calculate_percentile_sqlite(column, *percentiles)
      # SQLite 3.25+ - Use optimized CTE approach
      # Avoids COUNT(*) OVER() overhead by calculating count once
      calculate_percentile_with_cte(column, percentiles, use_greatest: false)
    end

    def calculate_percentile_with_cte(column, percentiles, use_greatest:)
      quoted_column = connection.quote_column_name(column)

      when_clauses = percentiles.map do |p|
        quoted_p = connection.quote(p)
        # Calculate target row number for this percentile
        # For p=0.95 and 100 rows, we want row 95 (ceiling of 0.95 * 100)
        row_calc = if p == 0.0
          "1"
        elsif use_greatest
          # MySQL: GREATEST ensures we get at least row 1
          "GREATEST(1, CEIL(#{quoted_p} * total_rows))"
        else
          # SQLite: Use MAX and CAST for the same effect
          "MAX(1, CAST(CEIL(#{quoted_p} * total_rows) AS INTEGER))"
        end
        "MAX(CASE WHEN row_num = #{row_calc} THEN #{quoted_column} END) AS p_#{p.to_s.gsub('.', '_')}"
      end.join(", ")

      # Optimized approach using CTEs:
      # 1. First CTE gets the base data
      # 2. Second CTE calculates row count once (not per row like COUNT(*) OVER())
      # 3. Third CTE assigns row numbers
      # 4. Final query uses CROSS JOIN to combine count with ranked data
      sql = <<~SQL
        WITH base_data AS (
          SELECT #{quoted_column}
          FROM (#{to_sql}) AS subquery
          WHERE #{quoted_column} IS NOT NULL
        ),
        row_count AS (
          SELECT COUNT(*) as total_rows FROM base_data
        ),
        ranked AS (
          SELECT #{quoted_column},
                 ROW_NUMBER() OVER (ORDER BY #{quoted_column}) AS row_num
          FROM base_data
        )
        SELECT #{when_clauses}
        FROM ranked
        CROSS JOIN row_count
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
