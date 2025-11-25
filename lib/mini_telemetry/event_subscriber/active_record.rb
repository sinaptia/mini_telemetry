module MiniTelemetry
  module EventSubscriber
    class ActiveRecord < Base
      def call(event)
        return if skip_sql?(event)

        super
      rescue ::ActiveRecord::StatementInvalid, ::ActiveRecord::NoDatabaseError
        nil
      end

      private

      SKIPPED_SQL_PATTERNS = [
        /^(BEGIN|COMMIT|ROLLBACK|SAVEPOINT)/i,
        /\bmini_telemetry_\w+/i,
        /\bsessions\b/i
      ].freeze

      SKIPPED_NAME_PATTERNS = [
        /ActiveRecord::(SchemaMigration|InternalMetadata)/
      ].freeze

      def skip_sql?(event)
        schema_operation?(event) ||
          internal_rails_query?(event) ||
          skipped_sql_pattern?(event)
      end

      def schema_operation?(event)
        event.payload[:name] == "SCHEMA"
      end

      def internal_rails_query?(event)
        name = event.payload[:name]
        SKIPPED_NAME_PATTERNS.any? { |pattern| name&.match?(pattern) }
      end

      def skipped_sql_pattern?(event)
        sql = event.payload[:sql]
        SKIPPED_SQL_PATTERNS.any? { |pattern| sql&.match?(pattern) }
      end

      def filter_payload(payload)
        payload.except :connection, :transaction
      end

      def find_or_create_identifier(event)
        Identifier.find_or_create_by!(name: event.payload[:name]) do |identifier|
          identifier.event_name = event.name
        end
      end
    end
  end
end
