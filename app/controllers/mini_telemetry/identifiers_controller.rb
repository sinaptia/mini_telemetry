module MiniTelemetry
  class IdentifiersController < ApplicationController
    before_action :set_filters
    before_action :set_identifier, only: %i[ show ]

    def index
      @identifiers = Page.new Identifier.joins(:events).where(events: @filters).order(:name).distinct, page: params[:page].to_i
    end

    def show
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

    def set_identifier
      @identifier = Identifier.find params.expect(:id)
    end

    def set_filters
      @filters = {
        created_at: (params.dig(:filter, :created_at_start).try(:in_time_zone)..params.dig(:filter, :created_at_end).try(:in_time_zone)).presence
      }.compact
    end
  end
end
