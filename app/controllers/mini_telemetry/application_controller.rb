module MiniTelemetry
  class ApplicationController < ActionController::Base
    skip_before_action :verify_authenticity_token, if: -> { request.format.json? }

    private

    def filter_param
      {}
    end
    helper_method :filter_param

    def sort_param
      {}
    end
    helper_method :sort_param
  end
end
