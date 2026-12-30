class UserMailer < ApplicationMailer
  def magic_link(token)
    @token = token
    mail(to: params.fetch(:email), subject: t(".subject", app: AppConfig.app_name))
  end

  def email_confirmation
    @token = params.fetch(:address).generate_token_for(:confirmation)
    mail(to: params.fetch(:address).email, subject: t(".subject", app: AppConfig.app_name))
  end

  def registration(token)
    @token = token
    mail(to: params.fetch(:email), subject: t(".subject", app: AppConfig.app_name))
  end

  def invitation(token)
    @token = token
    mail(to: params.fetch(:email), subject: t(".subject", app: AppConfig.app_name))
  end
end
