module MiniTelemetry
  class MetricsController < ApplicationController
    before_action :set_filters
    before_action :set_identifier
    before_action :set_metric

    def show
      @metric_value = @identifier.send @metric, @filters[:created_at]
    end

    private

    def set_filters
      @filters = {
        created_at: (params.dig(:filter, :created_at_start).try(:in_time_zone)..params.dig(:filter, :created_at_end).try(:in_time_zone)).presence
      }.compact
    end

    def set_identifier
      @identifier = Identifier.find params[:identifier_id]
    end

    def set_metric
      @metric = params[:id]

      raise "Invalid metric" unless %w[ p50_duration p95_duration p99_duration slow? throughput impact_score error_rate ].include? @metric
    end
  end
end
