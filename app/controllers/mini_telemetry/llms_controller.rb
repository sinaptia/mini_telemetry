module MiniTelemetry
  class LlmsController < ApplicationController
    def index
      markdown_content = render_to_string(template: "mini_telemetry/llms/index", formats: [ :md ])
      render plain: markdown_content
    end
  end
end
