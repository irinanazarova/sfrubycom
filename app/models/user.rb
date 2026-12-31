class User < ApplicationRecord
  AUDIENCES = %w[engineer recruiter].freeze
  NAME_MAX_LENGTH = 120
  FEEDBACK_REQUEST_DELAY = 3.days

  has_secure_token :auth_token

  before_destroy :end_blog_subscriptions

  has_one :profile, class_name: "User::Profile", dependent: :delete, inverse_of: :user
  has_many :emails, class_name: "User::Email", dependent: :delete_all, inverse_of: :user
  has_many :oauth_providers, dependent: :delete_all
  has_many :api_tokens, dependent: :destroy
  has_many :invitations, dependent: :delete_all
  has_many :job_marks, dependent: :delete_all
  has_many :job_alerts, dependent: :delete_all
  has_one :recruiter, dependent: :delete
  has_many :introductions, dependent: :delete_all
  has_many :proposals, dependent: :destroy
  has_many :product_events
  has_many :stage_changes, class_name: "Introduction::StageChange", dependent: :nullify
  has_many :revisions, dependent: :nullify
  has_many :feedbacks, dependent: :nullify
  has_many :impersonations, dependent: :nullify, inverse_of: :user
  has_many :impersonations_as_organizer, class_name: "Impersonation", foreign_key: :organizer_id, dependent: :nullify, inverse_of: :organizer
  has_many :people, dependent: :nullify
  has_many :talks, -> { distinct }, through: :people

  accepts_nested_attributes_for :profile, update_only: true

  enum :audience, AUDIENCES.index_with(&:itself), default: "engineer", validate: true

  normalizes :email, with: -> { it.strip.downcase }

  validates :name, :email, presence: true
  validates :name, length: {maximum: NAME_MAX_LENGTH}, if: :will_save_change_to_name?
  validates :email, uniqueness: true
  validates :email, format: {with: URI::MailTo::EMAIL_REGEXP}, if: :will_save_change_to_email?
  validate :email_not_confirmed_by_another_user, if: :will_save_change_to_email?

  before_destroy :anonymize_product_events

  scope :feedback_request_due, ->(now = Time.current) { where(admin: false, feedback_requested_at: nil, created_at: ..now - FEEDBACK_REQUEST_DELAY) }
  scope :admins, -> { where(admin: true) }

  def self.with_confirmed_address(email) = find_by(email:) || User::Email.confirmed.find_by(email:)&.user

  def confirmed_addresses = [email, *emails.confirmed.pluck(:email)]

  def introduced_before? = introductions.where.not(passed_on_at: nil).exists?

  def attended_gatherings
    [*gatherings_of(CheckIn), *gatherings_of(Hosting), *spoken_at_gatherings].uniq.sort_by(&:held_on).reverse
  end

  def record_feedback_request(at: Time.current)
    with_lock { feedback_requested_at.nil? && update!(feedback_requested_at: at) }
  end

  def github_uid = oauth_providers.find { it.provider == "github" }&.uid

  private

  def gatherings_of(attendance_records) = attendance_records.of_emails(confirmed_addresses).includes(:gathering).map(&:gathering)

  def spoken_at_gatherings = talks.includes(:event, :conference).map(&:gathering).select(&:over?)

  def anonymize_product_events = product_events.update_all(user_id: nil, subject_type: nil, subject_id: nil)

  def end_blog_subscriptions = BlogSubscription.where(email: confirmed_addresses).delete_all

  def email_not_confirmed_by_another_user
    errors.add(:email, :taken) if User::Email.confirmed.where.not(user_id: id).exists?(email:)
  end
end
