require "test_helper"

module MiniTelemetry
  class IdentifierTest < ActiveSupport::TestCase
    setup do
      @identifier = mini_telemetry_identifiers(:one)
      @identifier.events.destroy_all
      @time_range = 1.hour.ago..Time.current

      (1..100).each do |duration|
        @identifier.events.create!(
          allocations: 1000,
          cpu_time: 1.0,
          duration: duration.to_f,
          end: Time.current.to_f,
          gc_time: 0.1,
          idle_time: 0.5,
          time: Time.current.to_f,
          transaction_id: SecureRandom.uuid,
          created_at: 30.minutes.ago
        )
      end

      # Create one event outside the time range
      @identifier.events.create!(
        allocations: 1000,
        cpu_time: 1.0,
        duration: 1.0,
        end: Time.current.to_f,
        gc_time: 0.1,
        idle_time: 0.5,
        time: Time.current.to_f,
        transaction_id: SecureRandom.uuid,
        created_at: 2.hours.ago
      )
    end

    test "metrics returns throughput as count of events in time range" do
      assert_equal 100, @identifier.metrics(@time_range)[:throughput]
    end

    test "metrics returns error_rate as percentage of events with errors" do
      # Mark 33 events as errored
      @identifier.events.limit(33).each do |event|
        event.update!(payload: { exception: "Error" })
      end

      error_rate = @identifier.metrics(@time_range)[:error_rate]
      assert_in_delta 33.0, error_rate, 1.0
    end

    test "metrics returns error_rate as 0 when throughput is 0" do
      @identifier.events.destroy_all

      assert_equal 0.0, @identifier.metrics(@time_range)[:error_rate]
    end

    test "metrics returns p50_duration as median duration" do
      assert_in_delta 50.5, @identifier.metrics(@time_range)[:p50_duration], 0.5
    end

    test "metrics returns p95_duration as 95th percentile duration" do
      assert_in_delta 95.0, @identifier.metrics(@time_range)[:p95_duration], 0.5
    end

    test "metrics returns p99_duration as 99th percentile duration" do
      assert_in_delta 99.0, @identifier.metrics(@time_range)[:p99_duration], 0.5
    end

    test "metrics returns p100_duration as max duration" do
      assert_equal 100.0, @identifier.metrics(@time_range)[:p100_duration]
    end

    test "metrics returns impact_score as throughput times p100_duration divided by 1000" do
      metrics = @identifier.metrics(@time_range)
      expected_impact = (metrics[:throughput] * metrics[:p100_duration]) / 1000

      assert_equal expected_impact, metrics[:impact_score]
    end
  end
end
