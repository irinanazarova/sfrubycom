module Auth
  class RegistrationsController < ApplicationController
    before_action :require_token

    def new
      return_after_auth_to(@registration_token.return_path) if @registration_token.return_path
      @registration_form = RegistrationForm.new(token: params[:token], email: @registration_token.email)
    end

    def create
      @registration_form = RegistrationForm.new(registration_params.merge(email: @registration_token.email))

      if (user = @registration_form.save)
        login_user!(user)
        redirect_to after_authentication_path, notice: t(invitation_waiting? ? ".welcome_with_invitation" : ".welcome")
      else
        render :new, status: :unprocessable_content
      end
    end

    private

    def invitation_waiting? = Invitation.open.exists?(code: session[:invitation_code])

    def registration_params
      params.expect(auth_registration: [:token, :name])
    end

    def require_token
      @registration_token = RegistrationToken.lookup(params[:token] || params.dig(:auth_registration, :token))

      if @registration_token.nil?
        redirect_to auth_sign_in_path, alert: t("auth.registrations.invalid")
      elsif User.with_confirmed_address(@registration_token.email)
        redirect_to auth_sign_in_path, alert: t("auth.registrations.registered")
      end
    end
  end
end
