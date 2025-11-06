require "test_helper"

module MiniTelemetry
  class MetricsControllerTest < ActionDispatch::IntegrationTest
    include Engine.routes.url_helpers

    setup do
      @identifier = mini_telemetry_identifiers(:one)
    end

    test "should show p50_duration metric" do
      get identifier_metric_url(@identifier, :p50_duration)
      assert_response :success
    end

    test "should show p95_duration metric" do
      get identifier_metric_url(@identifier, :p95_duration)
      assert_response :success
    end

    test "should show p99_duration metric" do
      get identifier_metric_url(@identifier, :p99_duration)
      assert_response :success
    end

    test "should show throughput metric" do
      get identifier_metric_url(@identifier, :throughput)
      assert_response :success
    end

    test "should show impact_score metric" do
      get identifier_metric_url(@identifier, :impact_score)
      assert_response :success
    end

    test "should show error_rate metric" do
      get identifier_metric_url(@identifier, :error_rate)
      assert_response :success
    end

    test "should show metric with date filters" do
      get identifier_metric_url(@identifier, :p50_duration, filter: {
        created_at_start: 1.day.ago.to_s,
        created_at_end: Time.now.to_s
      })
      assert_response :success
    end

    test "should reject invalid metric" do
      assert_raises RuntimeError do
        get identifier_metric_url(@identifier, :invalid_metric)
      end
    end
  end
end
