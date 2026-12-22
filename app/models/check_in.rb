class CheckIn < ApplicationRecord
  belongs_to :gathering, polymorphic: true

  validates :email_digest, :checked_in_at, presence: true
  validates :email_digest, uniqueness: {scope: %i[gathering_type gathering_id]}

  scope :of_emails, ->(emails) { where(email_digest: emails.map { digest(it) }) }

  class << self
    def digest(email) = OpenSSL::HMAC.hexdigest("SHA256", digest_key, User.normalize_value_for(:email, email))

    def due_gatherings(now: Time.current)
      [Event, Conference].flat_map { it.check_ins_due(now).to_a }.sort_by { it.check_ins_attempted_at || Time.zone.at(0) }
    end

    private

    def digest_key = @digest_key ||= Rails.application.key_generator.generate_key("check_ins/email_digest")
  end
end
