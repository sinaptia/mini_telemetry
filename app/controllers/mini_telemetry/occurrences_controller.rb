module MiniTelemetry
  class OccurrencesController < ApplicationController
    include JsonPagination

    before_action :set_error
    before_action :set_filters
    before_action :set_occurrence, only: %i[ show ]

    def index
      @occurrences = Page.new @error.occurrences.where(**@filters).order(created_at: :desc), page: params[:page].to_i

      respond_to do |format|
        format.html
        format.json do
          render json: {
            occurrences: @occurrences.records,
            pagination: json_pagination(@occurrences)
          }
        end
      end
    end

    def show
      respond_to do |format|
        format.html
        format.json { render json: { occurrence: @occurrence } }
      end
    end

    private

    def set_error
      @error = Error.find params[:error_id]
    end

    def filter_param
      {
        filter: {
          created_at_start: @filters[:created_at]&.begin.presence,
          created_at_end: @filters[:created_at]&.end.presence
        }
      }.compact
    end

    def set_occurrence
      @occurrence = @error.occurrences.find(params[:id])
    end

    def set_filters
      @filters = {
        created_at: (params.dig(:filter, :created_at_start).try(:in_time_zone)..params.dig(:filter, :created_at_end).try(:in_time_zone)).presence
      }.compact
    end
  end
end
