module MiniTelemetry
  class Error < ApplicationRecord
    has_many :occurrences, dependent: :destroy

    scope :unresolved, -> { where resolved_at: nil }

    def resolve
      update resolved_at: Time.current
    end

    def resolved?
      resolved_at.present?
    end
  end
end
