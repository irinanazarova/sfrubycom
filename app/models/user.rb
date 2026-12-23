class User < ApplicationRecord
  AUDIENCES = %w[engineer recruiter].freeze

  has_secure_token :auth_token

  has_one :profile, class_name: "User::Profile", dependent: :delete, inverse_of: :user
  has_many :emails, class_name: "User::Email", dependent: :delete_all, inverse_of: :user
  has_many :oauth_providers, dependent: :delete_all
  has_many :api_tokens, dependent: :destroy
  has_many :invitations, dependent: :delete_all
  has_many :job_marks, dependent: :delete_all
  has_many :job_alerts, dependent: :delete_all
  has_many :people, dependent: :nullify
  has_many :talks, -> { distinct }, through: :people

  accepts_nested_attributes_for :profile, update_only: true

  enum :audience, AUDIENCES.index_with(&:itself), default: "engineer", validate: true

  normalizes :email, with: -> { it.strip.downcase }

  validates :name, :email, presence: true
  validates :email, uniqueness: true
  validate :email_not_confirmed_by_another_user, if: :will_save_change_to_email?

  scope :admins, -> { where(admin: true) }

  def self.with_confirmed_address(email) = find_by(email:) || User::Email.confirmed.find_by(email:)&.user

  def confirmed_addresses = [email, *emails.confirmed.pluck(:email)]

  def attended_gatherings
    CheckIn.of_emails(confirmed_addresses).includes(:gathering).map(&:gathering).uniq.sort_by(&:held_on).reverse
  end

  def github_uid = oauth_providers.find { it.provider == "github" }&.uid

  private

  def email_not_confirmed_by_another_user
    errors.add(:email, :taken) if User::Email.confirmed.where.not(user_id: id).exists?(email:)
  end
end
