module MiniTelemetry
  class Identifier < ApplicationRecord
    has_many :events, dependent: :destroy

    def self.with_metrics(filters)
      from("(#{aggregated_metrics(filters).to_sql}) AS mini_telemetry_identifiers")
    end

    def self.aggregated_metrics(filters)
      select(
        "#{table_name}.id",
        "#{table_name}.name",
        "#{table_name}.event_name",
        "#{table_name}.created_at",
        "#{table_name}.updated_at",
        "COUNT(events.id) as throughput",
        "(COUNT(events.id) * MAX(events.duration)) / 1000.0 as impact_score",
        "(COUNT(CASE WHEN events.errored THEN 1 END) * 100.0 / NULLIF(COUNT(events.id), 0)) as error_rate"
      )
      .joins(:events)
      .where(events: filters)
      .group(
        "#{table_name}.id",
        "#{table_name}.name",
        "#{table_name}.event_name",
        "#{table_name}.created_at",
        "#{table_name}.updated_at"
      )
    end

    def error_rate(time_range)
      return 0.0 if throughput(time_range) == 0
      events.with_errors.where(created_at: time_range).count * 100 / throughput(time_range)
    end

    def impact_score(time_range)
      duration = p100_duration(time_range)
      return 0.0 if duration.nil?
      (throughput(time_range) * duration) / 1000
    end

    # p50_duration
    # p95_duration
    # p99_duration
    # p100_duration
    [ 50, 95, 99, 100 ].each do |n|
      define_method(:"p#{n}_duration") { |time_range| events.where(created_at: time_range).percentile(:duration, n / 100.0) || 0.0 }
    end

    def slow?(time_range)
      return if MiniTelemetry.slow_thresholds[event_name].blank?

      p95_duration(time_range) > MiniTelemetry.slow_thresholds[event_name]
    end

    def throughput(time_range) = events.where(created_at: time_range).count
  end
end
