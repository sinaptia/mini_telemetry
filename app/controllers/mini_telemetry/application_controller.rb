module MiniTelemetry
  class ApplicationController < ActionController::Base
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
