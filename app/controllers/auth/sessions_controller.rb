module Auth
  class SessionsController < ApplicationController
    skip_before_action :refuse_change, only: :destroy

    def new
      session[:redirect_on_auth] = url_from(params[:return_to]) if params[:return_to]
      @magic_link_form = RequestMagicLinkForm.new
    end

    def destroy
      logout_user!

      redirect_to auth_sign_in_path, status: :see_other
    end
  end
end
