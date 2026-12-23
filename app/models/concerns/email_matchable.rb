module EmailMatchable
  extend ActiveSupport::Concern

  included do
    belongs_to :gathering, polymorphic: true

    validates :email_digest, presence: true, uniqueness: {scope: %i[gathering_type gathering_id]}

    scope :of_emails, ->(emails) { where(email_digest: emails.map { EmailMatchable.digest(it) }) }
  end

  def self.digest(email) = OpenSSL::HMAC.hexdigest("SHA256", digest_key, User.normalize_value_for(:email, email))

  def self.digest_key = @digest_key ||= Rails.application.key_generator.generate_key("check_ins/email_digest")
  private_class_method :digest_key
end
