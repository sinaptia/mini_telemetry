module MiniTelemetry
  class Event < ApplicationRecord
    belongs_to :identifier

    before_validation :set_errored_from_payload

    scope :with_errors, -> { where errored: true }

    def slow?
      return if MiniTelemetry.slow_thresholds[identifier.event_name].blank?

      duration > MiniTelemetry.slow_thresholds[identifier.event_name]
    end

    private

    def set_errored_from_payload
      self.errored = payload.key?("exception") if payload.present?
    end
  end
end
