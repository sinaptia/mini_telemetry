module MiniTelemetry
  class Engine < ::Rails::Engine
    isolate_namespace MiniTelemetry

    initializer "mini_telemetry.error_subscribe" do
      if MiniTelemetry.enabled?
        Rails.error.subscribe ErrorSubscriber.new
      end
    end

    initializer "mini_telemetry.event_subscribe" do
      if MiniTelemetry.enabled?
        ActiveSupport::Notifications.subscribe "process_action.action_controller", EventSubscriber::ActionController.new
        ActiveSupport::Notifications.subscribe "perform.active_job", EventSubscriber::ActiveJob.new
        ActiveSupport::Notifications.subscribe "sql.active_record", EventSubscriber::ActiveRecord.new
      end
    end

    initializer "mini_telemetry.assets" do |app|
      app.config.assets.paths << root.join("app/assets/stylesheets")
      app.config.assets.paths << root.join("app/assets/images")
      app.config.assets.paths << root.join("app/javascript")

      app.config.assets.precompile += %w[
        mini_telemetry/application.css
        mini_telemetry/bulma.min.css
        mini_telemetry/application.js
        mini_telemetry/controllers/application.js
        mini_telemetry/controllers/index.js
      ]
    end

    initializer "mini_telemetry.importmap", after: "importmap" do |app|
      MiniTelemetry.importmap.draw(root.join("config/importmap.rb"))
      MiniTelemetry.importmap.cache_sweeper(watches: root.join("app/javascript"))

      ActiveSupport.on_load(:action_controller_base) do
        before_action { MiniTelemetry.importmap.cache_sweeper.execute_if_updated }
      end
    end
  end
end
