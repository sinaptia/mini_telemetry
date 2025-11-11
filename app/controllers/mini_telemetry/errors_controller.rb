module MiniTelemetry
  class ErrorsController < ApplicationController
    include JsonPagination

    before_action :set_error, only: %i[ show resolve ]
    before_action :set_filters, except: %i[ resolve ]

    def index
      @errors = Page.new Error.joins(:occurrences).unresolved.where(occurrences: @filters).group(:id).order(Arel.sql("MAX(occurrences.created_at) DESC")), page: params[:page].to_i

      respond_to do |format|
        format.html
        format.json do
          render json: {
            errors: @errors.records,
            pagination: json_pagination(@errors)
          }
        end
      end
    end

    def show
      respond_to do |format|
        format.html
        format.json { render json: { error: @error } }
      end
    end

    def resolve
      @error.resolve

      respond_to do |format|
        format.html { redirect_to errors_path, notice: "Error was successfully resolved.", status: :see_other }
        format.json { render json: { message: "Error was successfully resolved." } }
      end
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
      @error = Error.find params[:id]
    end

    def set_filters
      @filters = {
        created_at: (params.dig(:filter, :created_at_start).try(:in_time_zone)..params.dig(:filter, :created_at_end).try(:in_time_zone)).presence
      }.compact
    end
  end
end
