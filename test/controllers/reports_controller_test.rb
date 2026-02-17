require "test_helper"

class ReportsControllerTest < ActionDispatch::IntegrationTest
  test "redirects guests to sign in" do
    get reports_url
    assert_redirected_to new_user_session_path
  end
end
