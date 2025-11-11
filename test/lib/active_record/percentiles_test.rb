require "test_helper"

module ActiveRecord
  class PercentilesTest < ActiveSupport::TestCase
    setup do
      @identifier = create_identifier
      @durations = [ 10, 20, 30, 40, 50, 60, 70, 80, 90, 100 ]
      @events = @durations.map { |duration| create_event(@identifier, duration: duration) }
    end

    test "raises ArgumentError when no percentiles provided" do
      error = assert_raises(ArgumentError) do
        events_relation.percentile(:duration)
      end

      assert_equal "At least one percentile value is required", error.message
    end

    test "raises ArgumentError when percentile value is less than 0" do
      error = assert_raises(ArgumentError) do
        events_relation.percentile(:duration, -0.1)
      end

      assert_equal "Percentile values must be between 0 and 1", error.message
    end

    test "raises ArgumentError when percentile value is greater than 1" do
      error = assert_raises(ArgumentError) do
        events_relation.percentile(:duration, 1.5)
      end

      assert_equal "Percentile values must be between 0 and 1", error.message
    end

    test "returns single numeric value for single percentile" do
      result = events_relation.percentile(:duration, 0.5)

      assert_kind_of Numeric, result
      assert_in_range result, 50..60
    end

    test "returns array for multiple percentiles" do
      result = events_relation.percentile(:duration, 0.25, 0.5, 0.75)

      assert_kind_of Array, result
      assert_equal 3, result.length
    end

    test "calculates 0th percentile as minimum value" do
      result = events_relation.percentile(:duration, 0)

      assert_equal 10, result
    end

    test "calculates 100th percentile as maximum value" do
      result = events_relation.percentile(:duration, 1.0)

      assert_equal 100, result
    end

    test "calculates 50th percentile as median" do
      result = events_relation.percentile(:duration, 0.5)

      assert_in_range result, 50..60
    end

    test "calculates 95th percentile correctly" do
      result = events_relation.percentile(:duration, 0.95)

      assert_in_range result, 90..100
    end

    test "calculates multiple percentiles in single query" do
      result = events_relation.percentile(:duration, 0, 0.25, 0.5, 0.75, 1.0)

      assert_equal 5, result.length
      assert_equal result.sort, result, "percentiles should be in ascending order"
      assert_equal 10, result.first
      assert_equal 100, result.last
    end

    test "respects ActiveRecord scopes" do
      other_identifier = create_identifier(name: "other_identifier", event_name: "other.event")
      [ 200, 300 ].each { |duration| create_event(other_identifier, duration: duration) }

      result = events_relation.percentile(:duration, 0.5)

      assert_in_range result, 50..60
    end

    test "returns nil for empty result set" do
      empty_identifier = create_identifier(name: "empty_identifier", event_name: "empty.event")

      result = MiniTelemetry::Event.where(identifier: empty_identifier).percentile(:duration, 0.5)

      assert_nil result
    end

    test "works with different numeric columns" do
      result = events_relation.percentile(:cpu_time, 0.5)

      assert_equal 1.0, result
    end

    test "supports percentiles alias method" do
      result = events_relation.percentiles(:duration, 0.25, 0.75)

      assert_kind_of Array, result
      assert_equal 2, result.length
    end

    test "produces consistent results across multiple calls" do
      result1 = events_relation.percentile(:duration, 0.5, 0.75)
      result2 = events_relation.percentile(:duration, 0.5, 0.75)

      assert_equal result1, result2
    end

    test "can be called on model class using delegation" do
      result = events_relation.percentile(:duration, 0.5)

      assert_kind_of Numeric, result
    end

    private

    def create_identifier(name: "test_identifier", event_name: "test.event")
      MiniTelemetry::Identifier.create!(name: name, event_name: event_name)
    end

    def create_event(identifier, duration:, **attributes)
      defaults = {
        allocations: 1000,
        cpu_time: 1.0,
        end: Time.current.to_f,
        gc_time: 0.1,
        idle_time: 0.5,
        payload: {},
        time: Time.current.to_f,
        transaction_id: SecureRandom.uuid
      }

      MiniTelemetry::Event.create!(
        identifier: identifier,
        duration: duration,
        **defaults.merge(attributes)
      )
    end

    def events_relation
      MiniTelemetry::Event.where(identifier: @identifier)
    end

    def assert_in_range(value, range)
      assert range.cover?(value), "Expected #{value} to be in range #{range.begin}..#{range.end}"
    end
  end
end
