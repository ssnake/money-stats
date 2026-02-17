require "test_helper"

class SettingsControllerTest < ActionDispatch::IntegrationTest
  test "redirects guests to sign in" do
    get settings_url
    assert_redirected_to new_user_session_path
  end
end
