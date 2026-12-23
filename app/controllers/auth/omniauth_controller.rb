module Auth
  class OmniauthController < ApplicationController
    skip_forgery_protection

    CONNECT_PARAM = "connect"

    def create
      return connect if signed_in_user && request.env["omniauth.params"]&.key?(CONNECT_PARAM)

      form = OAuthForm.new(**omniauth_params, **user_params, invitation_code: session[:invitation_code])

      if (user = form.save)
        login_user!(user)
        redirect_to after_authentication_path, notice: t("auth.signed_in"), alert: form.errors.full_messages.to_sentence.presence
      else
        session.delete(:invitation_code)
        redirect_to auth_sign_in_path, alert: t(".failed", errors: form.errors.full_messages.to_sentence)
      end
    end

    def failure
      return redirect_to(my_profile_path, alert: t(".not_connected")) if signed_in_user

      redirect_to auth_sign_in_path, alert: t(".not_signed_in")
    end

    private

    def connect
      return refuse_change if session.key?(:impersonation_id)

      form = ConnectionForm.new(user: signed_in_user, **omniauth_params, invitation_code: session[:invitation_code])
      outcome = form.save ? {notice: t(".connected")} : {alert: form.errors.full_messages.to_sentence}
      redirect_to my_profile_path, **outcome
    end

    def user_params
      {email: omniauth.info.email, name: omniauth.info.name || omniauth.info.nickname}
    end

    def omniauth_params
      {provider: omniauth.provider, uid: omniauth.uid, github_login: (omniauth.info.nickname if omniauth.provider == "github")}
    end

    def omniauth
      request.env["omniauth.auth"]
    end
  end
end
