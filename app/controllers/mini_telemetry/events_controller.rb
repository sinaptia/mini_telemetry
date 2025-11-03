module MiniTelemetry
  class EventsController < ApplicationController
    include Sortable

    helper_method :filter_param

    before_action :set_event, only: %i[ show ]
    before_action :set_filters, only: %i[ index ]

    def index
      @identifiers = Identifier.order(:name)

      @events = Page.new Event.where(**@filters).order(sort_column => sort_direction), page: params[:page].to_i
    end

    def show
    end

    private

    def default_sort_column
      :created_at
    end

    def filter_param
      {
        filter: {
          identifier_id: @filters[:identifier_id].presence,
          created_at_start: @filters[:created_at]&.begin.presence,
          created_at_end: @filters[:created_at]&.end.presence
        }
      }.compact
    end

    def set_event
      @event = Event.find params[:id]
    end

    def set_filters
      @filters = {
        identifier_id: params.dig(:filter, :identifier_id).presence,
        created_at: (params.dig(:filter, :created_at_start).try(:in_time_zone)..params.dig(:filter, :created_at_end).try(:in_time_zone)).presence
      }.compact
    end
  end
end
