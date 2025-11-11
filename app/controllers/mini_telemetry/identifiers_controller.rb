module MiniTelemetry
  class IdentifiersController < ApplicationController
    include JsonPagination
    include Sortable

    before_action :set_filters
    before_action :set_identifier, only: %i[ show ]

    def index
      @identifiers = Page.new Identifier.with_metrics(@filters).order(sort_column => sort_direction), page: params[:page].to_i

      respond_to do |format|
        format.html
        format.json do
          render json: {
            identifiers: @identifiers.records,
            pagination: json_pagination(@identifiers)
          }
        end
      end
    end

    def show
      @metrics = @identifier.metrics @filters[:created_at]

      respond_to do |format|
        format.html
        format.json do
          render json: {
            identifier: @identifier,
            metrics: @metrics
          }
        end
      end
    end

    private

    def default_sort_column
      "name"
    end

    def sortable_columns
      %w[ error_rate impact_score name throughput ]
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
