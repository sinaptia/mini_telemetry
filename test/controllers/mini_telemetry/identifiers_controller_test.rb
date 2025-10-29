require "test_helper"

module MiniTelemetry
  class IdentifiersControllerTest < ActionDispatch::IntegrationTest
    include Engine.routes.url_helpers

    setup do
      @identifier = mini_telemetry_identifiers(:one)
    end

    test "should get index" do
      get identifiers_url
      assert_response :success
    end

    test "should show identifier" do
      get identifier_url(@identifier)
      assert_response :success
    end
  end
end
