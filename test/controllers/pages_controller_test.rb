require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "landing page is available" do
    get root_url
    assert_response :success
  end
end
