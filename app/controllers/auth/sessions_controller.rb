module Auth
  class SessionsController < ApplicationController
    def new
      @magic_link_form = RequestMagicLinkForm.new
    end

    def destroy
      logout_user!

      redirect_to auth_sign_in_path, status: :see_other
    end
  end
end
