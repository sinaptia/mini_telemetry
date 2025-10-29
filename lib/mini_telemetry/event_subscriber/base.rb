module MiniTelemetry
  module EventSubscriber
    class Base
      def call(event)
        Event.create(
          allocations: event.allocations,
          cpu_time: event.cpu_time,
          duration: event.duration,
          end: event.end,
          gc_time: event.gc_time,
          identifier: find_or_create_identifier(event),
          idle_time: event.idle_time,
          payload: filter_payload(event.payload),
          time: event.time,
          transaction_id: event.transaction_id
        )
      end

      private

      def filter_payload(payload)
        payload
      end

      def find_or_create_identifier(event)
        raise NotImplementedError
      end
    end
  end
end
