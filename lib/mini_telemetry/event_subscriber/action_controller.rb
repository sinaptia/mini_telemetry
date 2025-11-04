module MiniTelemetry
  module EventSubscriber
    class ActionController < Base
      def call(event)
        return if event.payload[:controller].match? /^MiniTelemetry/

        super
      end

      private

      def filter_payload(payload)
        payload.except(:request, :response).tap do |p|
          p[:headers] = p[:headers].to_h.reject { |k, v| ![ String, Array, Hash, Numeric ].include? v.class }
        end
      end

      def find_or_create_identifier(event)
        Identifier.find_or_initialize_by(name: "#{event.payload[:controller]}##{event.payload[:action]}").tap do |identifier|
          identifier.update event_name: event.name
        end
      end
    end
  end
end
