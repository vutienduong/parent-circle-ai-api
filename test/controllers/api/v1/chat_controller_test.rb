require "test_helper"

class Api::V1::ChatControllerTest < ActionDispatch::IntegrationTest
  test "should get query" do
    get api_v1_chat_query_url
    assert_response :success
  end
end
