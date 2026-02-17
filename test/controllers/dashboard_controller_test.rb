require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  test "redirects guests to sign in" do
    get dashboard_url
    assert_redirected_to new_user_session_path
  end
end
