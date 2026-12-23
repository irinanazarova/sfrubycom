module Authenticated
  extend ActiveSupport::Concern

  included do
    helper_method :current_user
  end

  def current_user = signed_in_user

  private

  def signed_in_user
    return @signed_in_user if instance_variable_defined?(:@signed_in_user)

    @signed_in_user =
      if (auth_token = cookies.signed[:session_token])
        User.find_by(auth_token:)
      end
  end

  def authenticate!
    return if current_user

    session[:redirect_on_auth] = request.fullpath if request.get?
    redirect_to main_app.auth_sign_in_path
  end

  def after_authentication_path
    session.delete(:redirect_on_auth) || main_app.root_path
  end

  def login_user!(user)
    raise ArgumentError, "User must have auth token" unless user&.auth_token

    return_path = session.delete(:redirect_on_auth)
    reset_session

    session[:redirect_on_auth] = return_path if return_path

    cookies.signed.permanent[:session_token] = {value: user.auth_token, httponly: true}
    @signed_in_user = user
  end

  def logout_user!
    cookies.delete(:session_token)
    reset_session
    @signed_in_user = nil
  end
end
