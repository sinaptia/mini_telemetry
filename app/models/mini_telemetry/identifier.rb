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

    def metrics(time_range)
      relation = events.where created_at: time_range

      throughput = relation.count

      if throughput.zero?
        return {
          error_rate: 0.0,
          impact_score: 0.0,
          p50_duration: 0.0,
          p95_duration: 0.0,
          p99_duration: 0.0,
          p100_duration: 0.0,
          throughput: 0
        }
      end

      p50_duration, p95_duration, p99_duration, p100_duration = relation.percentiles(:duration, 0.5, 0.95, 0.99, 1)

      error_rate = relation.with_errors.count * 100.0 / throughput
      impact_score = throughput * p100_duration / 1000.0
      slow = if MiniTelemetry.slow_thresholds[event_name]
        p95_duration > MiniTelemetry.slow_thresholds[event_name]
      end

      {
        error_rate:,
        impact_score:,
        p50_duration:,
        p95_duration:,
        p99_duration:,
        p100_duration:,
        slow:,
        throughput:
      }
    end
  end
end
