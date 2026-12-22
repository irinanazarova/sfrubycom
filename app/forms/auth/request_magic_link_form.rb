module Auth
  class RequestMagicLinkForm < ApplicationForm
    self.model_name = "Auth::MagicLink"

    attribute :email

    validates :email, presence: true

    def submit!
      user = User.find_by(email:)
      UserMailer.with(user:).magic_link(MagicLink.generate_for(user)).deliver_later if user
      true
    end
  end
end
