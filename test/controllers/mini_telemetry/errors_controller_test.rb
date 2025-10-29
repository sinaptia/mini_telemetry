require "test_helper"

module MiniTelemetry
  class ErrorsControllerTest < ActionDispatch::IntegrationTest
    include Engine.routes.url_helpers

    setup do
      @error = mini_telemetry_errors(:one)
    end

    test "should get index" do
      get errors_url
      assert_response :success
    end

    test "should show error" do
      get error_url(@error)
      assert_response :success
    end

    test "should resolve error" do
      assert_changes -> { @error.reload.resolved_at }, from: nil do
        put resolve_error_url(@error)
      end
      assert_redirected_to errors_path
    end
  end
end
