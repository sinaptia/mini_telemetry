module MiniTelemetry
  module EventSubscriber
    class Base
      def call(event)
        return if Thread.current[:skip_mini_telemetry]

        Thread.current[:skip_mini_telemetry] = true
        return unless tables_exist?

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

        Thread.current[:skip_mini_telemetry] = false
      end

      private

      def tables_exist?
        @tables_exist ||= Event.table_exists?
      rescue ::ActiveRecord::NoDatabaseError, ::ActiveRecord::StatementInvalid
        false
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
