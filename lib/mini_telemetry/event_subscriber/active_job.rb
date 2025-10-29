module MiniTelemetry
  module EventSubscriber
    class ActiveJob < Base
      private

      def find_or_create_identifier(event)
        Identifier.find_or_initialize_by(name: "#{event.payload[:job].class.name} #{event.payload[:job].queue_name}").tap do |identifier|
          identifier.update event_name: event.name
        end
      end
    end
  end
end
