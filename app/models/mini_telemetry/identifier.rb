module MiniTelemetry
  class Identifier < ApplicationRecord
    has_many :events, dependent: :destroy

    def error_rate(time_range)
      return 0.0 if throughput(time_range) == 0
      events.with_errors.where(created_at: time_range).count * 100 / throughput(time_range)
    end

    def impact_score(time_range) = (throughput(time_range) * p100_duration(time_range)) / 1000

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
