require "test_helper"

module MiniTelemetry
  class ErrorTest < ActiveSupport::TestCase
    test "unresolved scope returns only unresolved errors" do
      unresolved_errors = Error.unresolved
      assert_includes unresolved_errors, mini_telemetry_errors(:one)
      assert_not_includes unresolved_errors, mini_telemetry_errors(:two)
    end

    test "resolve sets resolved_at to current time" do
      error = mini_telemetry_errors(:one)

      assert_changes -> { error.reload.resolved_at }, from: nil do
        error.resolve
      end

      assert_in_delta Time.current.to_i, error.resolved_at.to_i, 2
    end

    test "resolved? returns true when resolved_at is set" do
      error = mini_telemetry_errors(:one)

      assert_changes -> { error.reload.resolved? }, from: false, to: true do
        error.update(resolved_at: Time.current)
      end
    end
  end
end
