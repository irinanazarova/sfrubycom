module Auth
  class RegistrationsController < ApplicationController
    before_action :require_invitation

    def new
      @registration_form = RegistrationForm.new(token: params[:token], email: @invitation_token.email)
    end

    def create
      @registration_form = RegistrationForm.new(registration_params.merge(email: @invitation_token.email))

      if (user = @registration_form.save)
        login_user!(user)
        redirect_to after_authentication_path, notice: t(".welcome")
      else
        render :new, status: :unprocessable_content
      end
    end

    private

    def registration_params
      params.expect(auth_registration: [:token, :name])
    end

    def require_invitation
      @invitation_token = InvitationToken.lookup(params[:token] || params.dig(:auth_registration, :token))

      if @invitation_token.nil?
        redirect_to auth_sign_in_path, alert: t("auth.registrations.invalid")
      elsif User.with_confirmed_address(@invitation_token.email)
        redirect_to auth_sign_in_path, alert: t("auth.registrations.registered")
      end
    end
  end
end
