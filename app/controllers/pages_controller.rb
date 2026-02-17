class PagesController < ApplicationController
  def home
    return unless user_signed_in?

    redirect_to after_sign_in_path_for(current_user)
  end
end
