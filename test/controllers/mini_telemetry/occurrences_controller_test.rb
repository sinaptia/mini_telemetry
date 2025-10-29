require "test_helper"

module MiniTelemetry
  class OccurrencesControllerTest < ActionDispatch::IntegrationTest
    include Engine.routes.url_helpers

    setup do
      @occurrence = mini_telemetry_occurrences(:one)
      @error = @occurrence.error
    end

    test "should get index" do
      get error_occurrences_url(@error)
      assert_response :success
    end

    test "should show occurrence" do
      get error_occurrence_url(@error, @occurrence)
      assert_response :success
    end
  end
end
