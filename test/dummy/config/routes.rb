Rails.application.routes.draw do
  mount MiniTelemetry::Engine => "/mini_telemetry"
end
