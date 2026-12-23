module Auth
  class SessionsController < ApplicationController
    skip_before_action :refuse_change, only: :destroy

    def new
      @magic_link_form = RequestMagicLinkForm.new
    end

    def destroy
      impersonation&.stop
      logout_user!

      redirect_to auth_sign_in_path, status: :see_other
    end
  end
end
