require "test_helper"

module MiniTelemetry
  class IdentifierTest < ActiveSupport::TestCase
    test "throughput returns count of events in time range" do
      identifier = mini_telemetry_identifiers(:one)
      identifier.events.destroy_all
      time_range = 1.hour.ago..Time.current

      3.times do
        identifier.events.create!(
          allocations: 1000,
          cpu_time: 1.0,
          duration: 1.0,
          end: Time.current.to_f,
          gc_time: 0.1,
          idle_time: 0.5,
          time: Time.current.to_f,
          transaction_id: SecureRandom.uuid,
          created_at: 30.minutes.ago
        )
      end
      identifier.events.create!(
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

      assert_equal 3, identifier.throughput(time_range)
    end

    test "error_rate returns percentage of events with errors" do
      identifier = mini_telemetry_identifiers(:one)
      identifier.events.destroy_all
      time_range = 1.hour.ago..Time.current

      2.times do
        identifier.events.create!(
          allocations: 1000,
          cpu_time: 1.0,
          duration: 1.0,
          end: Time.current.to_f,
          gc_time: 0.1,
          idle_time: 0.5,
          payload: {},
          time: Time.current.to_f,
          transaction_id: SecureRandom.uuid,
          created_at: 30.minutes.ago
        )
      end
      identifier.events.create!(
        allocations: 1000,
        cpu_time: 1.0,
        duration: 1.0,
        end: Time.current.to_f,
        gc_time: 0.1,
        idle_time: 0.5,
        payload: { exception: "Error" },
        time: Time.current.to_f,
        transaction_id: SecureRandom.uuid,
        created_at: 30.minutes.ago
      )

      error_rate = identifier.error_rate(time_range)
      assert_in_delta 33.33, error_rate, 1.0
    end

    test "error_rate returns 0 when throughput is 0" do
      identifier = mini_telemetry_identifiers(:one)
      identifier.events.destroy_all
      time_range = 1.hour.ago..Time.current

      assert_equal 0.0, identifier.error_rate(time_range)
    end

    test "p50_duration returns median duration" do
      identifier = mini_telemetry_identifiers(:one)
      identifier.events.destroy_all
      time_range = 1.hour.ago..Time.current

      [ 1.0, 2.0, 3.0, 4.0, 5.0 ].each do |duration|
        identifier.events.create!(
          allocations: 1000,
          cpu_time: 1.0,
          duration: duration,
          end: Time.current.to_f,
          gc_time: 0.1,
          idle_time: 0.5,
          time: Time.current.to_f,
          transaction_id: SecureRandom.uuid,
          created_at: 30.minutes.ago
        )
      end

      assert_equal 3.0, identifier.p50_duration(time_range)
    end

    test "p95_duration returns 95th percentile duration" do
      identifier = mini_telemetry_identifiers(:one)
      identifier.events.destroy_all
      time_range = 1.hour.ago..Time.current

      (1..100).each do |duration|
        identifier.events.create!(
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

      assert_in_delta 95.0, identifier.p95_duration(time_range), 0.1
    end

    test "p99_duration returns 99th percentile duration" do
      identifier = mini_telemetry_identifiers(:one)
      identifier.events.destroy_all
      time_range = 1.hour.ago..Time.current

      (1..100).each do |duration|
        identifier.events.create!(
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

      assert_in_delta 99.0, identifier.p99_duration(time_range), 0.1
    end

    test "p100_duration returns max duration" do
      identifier = mini_telemetry_identifiers(:one)
      identifier.events.destroy_all
      time_range = 1.hour.ago..Time.current

      [ 1.0, 2.0, 10.0, 3.0 ].each do |duration|
        identifier.events.create!(
          allocations: 1000,
          cpu_time: 1.0,
          duration: duration,
          end: Time.current.to_f,
          gc_time: 0.1,
          idle_time: 0.5,
          time: Time.current.to_f,
          transaction_id: SecureRandom.uuid,
          created_at: 30.minutes.ago
        )
      end

      assert_equal 10.0, identifier.p100_duration(time_range)
    end

    test "impact_score calculates throughput times p100_duration divided by 1000" do
      identifier = mini_telemetry_identifiers(:one)
      identifier.events.destroy_all
      time_range = 1.hour.ago..Time.current

      3.times do |i|
        identifier.events.create!(
          allocations: 1000,
          cpu_time: 1.0,
          duration: (i + 1) * 10.0,
          end: Time.current.to_f,
          gc_time: 0.1,
          idle_time: 0.5,
          time: Time.current.to_f,
          transaction_id: SecureRandom.uuid,
          created_at: 30.minutes.ago
        )
      end

      throughput = identifier.throughput(time_range)
      p100 = identifier.p100_duration(time_range)
      expected_impact = (throughput * p100) / 1000

      assert_equal expected_impact, identifier.impact_score(time_range)
    end
  end
end
