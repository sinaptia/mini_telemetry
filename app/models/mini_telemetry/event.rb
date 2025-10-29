module MiniTelemetry
  class Event < ApplicationRecord
    belongs_to :identifier

    scope :with_errors, -> {
      case connection.adapter_name.downcase
      when "postgresql"
        where("payload ? :key", key: "exception")
      when "mysql2", "sqlite"
        where("JSON_EXTRACT(payload, '$.exception') IS NOT NULL")
      end
    }
  end
end
