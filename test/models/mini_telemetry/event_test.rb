require "test_helper"

module MiniTelemetry
  class EventTest < ActiveSupport::TestCase
    test "with_errors scope returns events with exception in payload" do
      identifier = mini_telemetry_identifiers(:one)

      event_with_error = Event.create!(
        identifier: identifier,
        duration: 1.0,
        payload: { exception: "SomeError" }
      )

      event_without_error = Event.create!(
        identifier: identifier,
        duration: 1.0,
        payload: {}
      )

      events_with_errors = Event.with_errors
      assert_includes events_with_errors, event_with_error
      assert_not_includes events_with_errors, event_without_error
    end
  end
end
