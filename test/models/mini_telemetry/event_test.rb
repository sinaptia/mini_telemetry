require "test_helper"

module MiniTelemetry
  class EventTest < ActiveSupport::TestCase
    test "with_errors scope returns events with exception in payload" do
      identifier = mini_telemetry_identifiers(:one)

      event_with_error = Event.create!(
        identifier: identifier,
        allocations: 1000,
        cpu_time: 1.0,
        duration: 1.0,
        end: Time.current.to_f,
        gc_time: 0.1,
        idle_time: 0.5,
        payload: { exception: "SomeError" },
        time: Time.current.to_f,
        transaction_id: SecureRandom.uuid
      )

      event_without_error = Event.create!(
        identifier: identifier,
        allocations: 1000,
        cpu_time: 1.0,
        duration: 1.0,
        end: Time.current.to_f,
        gc_time: 0.1,
        idle_time: 0.5,
        payload: {},
        time: Time.current.to_f,
        transaction_id: SecureRandom.uuid
      )

      events_with_errors = Event.with_errors
      assert_includes events_with_errors, event_with_error
      assert_not_includes events_with_errors, event_without_error
    end
  end
end
