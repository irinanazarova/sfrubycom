module Auth
  class RequestMagicLinkForm < ApplicationForm
    self.model_name = "Auth::MagicLink"

    attribute :email

    normalizes :email, with: -> { User.normalize_value_for(:email, it) }

    validates :email, presence: true

    def submit!
      user = User.with_confirmed_address(email)
      UserMailer.with(user:, address: email).magic_link(MagicLink.generate_for(user)).deliver_later if user
      true
    end
  end
end
