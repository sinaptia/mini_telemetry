module MiniTelemetry
  module EventSubscriber
    class ActiveRecord < Base
      def call(event)
        return if event.payload[:sql]&.match?(/mini_telemetry/) || event.payload[:name].blank?

        super
      end

      private

      def filter_payload(payload)
        payload.except(:connection, :transaction)
      end

      def find_or_create_identifier(event)
        Identifier.find_or_create_by!(name: event.payload[:name]) do |identifier|
          identifier.event_name = event.name
        end
      end
    end
  end
end
