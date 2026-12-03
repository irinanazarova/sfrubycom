module Auth
  class RequestMagicLinkForm < ApplicationForm
    self.model_name = "Auth::MagicLink"

    attribute :email

    validates :email, presence: true

    def submit!
      user = User.find_by(email:)
      return true unless user

      token = MagicLink.generate_for(user)

      ActiveRecord.after_all_transactions_commit do
        UserMailer.with(user:).magic_link(token).deliver_later
      end

      true
    end
  end
end
