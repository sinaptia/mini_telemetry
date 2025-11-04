module MiniTelemetry
  module EventSubscriber
    class Base
      def call(event)
        without_instrumentation do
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
      end

      private

      def instrumenting?
        Thread.current[:mini_telemetry_instrumenting] == true
      end

      def without_instrumentation
        return if instrumenting?

        Thread.current[:mini_telemetry_instrumenting] = true
        yield
      ensure
        Thread.current[:mini_telemetry_instrumenting] = false
      end

      def filter_payload(payload)
        payload
      end

      def find_or_create_identifier(event)
        raise NotImplementedError
      end
    end
  end
end
