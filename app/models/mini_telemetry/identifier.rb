module MiniTelemetry
  class Identifier < ApplicationRecord
    has_many :events, dependent: :destroy

    def self.with_metrics(filters)
      aggregated = select(
        "#{table_name}.*",
        "COUNT(mini_telemetry_events.id) AS throughput",
        "(COUNT(mini_telemetry_events.id) * MAX(mini_telemetry_events.duration)) / 1000.0 AS impact_score",
        "(COUNT(CASE WHEN mini_telemetry_events.errored THEN 1 END) * 100.0 / NULLIF(COUNT(mini_telemetry_events.id), 0)) AS error_rate"
      )
        .joins(:events)
        .where(mini_telemetry_events: filters)
        .group("#{table_name}.id")

      from("(#{aggregated.to_sql}) AS #{table_name}")
    end

    def error_rate(time_range)
      throughput = throughput time_range
      return 0.0 if throughput.zero?

      (events.with_errors.where(created_at: time_range).count * 100.0 / throughput).round(2)
    end

    def impact_score(time_range) = (throughput(time_range) * p100_duration(time_range)) / 1000.0

    # p50_duration
    # p95_duration
    # p99_duration
    # p100_duration
    [ 50, 95, 99, 100 ].each do |n|
      define_method(:"p#{n}_duration") { |time_range| events.where(created_at: time_range).percentile(:duration, n / 100.0) }
    end

    def throughput(time_range) = events.where(created_at: time_range).count
  end
end
