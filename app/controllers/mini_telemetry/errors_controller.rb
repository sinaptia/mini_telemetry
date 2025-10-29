module MiniTelemetry
  class ErrorsController < ApplicationController
    before_action :set_error, only: %i[ show resolve ]
    before_action :set_filters, except: %i[ resolve ]

    def index
      @errors = Page.new Error.joins(:occurrences).unresolved.where(occurrences: @filters).group(:id).order(Arel.sql("MAX(occurrences.created_at) DESC")), page: params[:page].to_i
    end

    def show
    end

    def resolve
      @error.resolve
      redirect_to errors_path, notice: "Error was successfully resolved.", status: :see_other
    end

    private

    def filter_param
      {
        filter: {
          created_at_start: @filters[:created_at]&.begin.presence,
          created_at_end: @filters[:created_at]&.end.presence
        }
      }.compact
    end

    def set_error
      @error = Error.find params.expect(:id)
    end

    def set_filters
      @filters = {
        created_at: (params.dig(:filter, :created_at_start).try(:in_time_zone)..params.dig(:filter, :created_at_end).try(:in_time_zone)).presence
      }.compact
    end
  end
end
