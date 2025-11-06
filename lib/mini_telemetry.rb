require "active_median"
require "importmap-rails"
require "stimulus-rails"
require "turbo-rails"

require "mini_telemetry/engine"
require "mini_telemetry/version"

module MiniTelemetry
  autoload :ErrorSubscriber, "mini_telemetry/error_subscriber"

  module EventSubscriber
    autoload :ActionController, "mini_telemetry/event_subscriber/action_controller"
    autoload :ActiveJob, "mini_telemetry/event_subscriber/active_job"
    autoload :ActiveRecord, "mini_telemetry/event_subscriber/active_record"
    autoload :Base, "mini_telemetry/event_subscriber/base"
  end

  mattr_accessor :importmap, default: Importmap::Map.new

  mattr_accessor :slow_thresholds, default: {
    "process_action.action_controller" => 500.0,
    "sql.active_record" => 100.0
  }
end
