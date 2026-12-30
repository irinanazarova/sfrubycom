module UnsubscribedByLink
  extend ActiveSupport::Concern

  included do
    skip_forgery_protection only: :create

    rescue_from ActiveSupport::MessageVerifier::InvalidSignature, ActiveSupport::MessageEncryptor::InvalidMessage do
      render "unsubscriptions/invalid_link", status: :not_found
    end
  end

  private

  def allow_browser(**) = nil
end
