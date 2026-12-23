class Invitation < ApplicationRecord
  TTL = 30.days
  GITHUB_PROFILE_PREFIX = %r{\A(?:@|(?:https?://)?(?:www\.)?github\.com/)}i

  belongs_to :person, optional: true
  belongs_to :user, optional: true
  belongs_to :company, optional: true

  has_secure_token :code

  enum :audience, User::AUDIENCES.index_with(&:itself), default: "engineer", validate: true

  normalizes :github_login, with: -> { it.strip.sub(GITHUB_PROFILE_PREFIX, "").delete_suffix("/").presence }

  before_validation(on: :create) { self.expires_at ||= TTL.from_now }

  validates :name, :expires_at, presence: true
  validates :github_login, presence: true, if: :person
  validates :company, presence: true, if: :recruiter?
  validates :company, absence: true, unless: :recruiter?
  validates :github_login, :person, absence: true, if: :recruiter?
  validates :github_login, format: {with: User::Profile::HANDLE_FORMAT}, allow_nil: true

  scope :open, ->(now = Time.current) { where(accepted_at: nil, revoked_at: nil, expires_at: now..) }

  def open?(now = Time.current) = accepted_at.nil? && revoked_at.nil? && expires_at.after?(now)

  def for_login?(login) = github_login.nil? || github_login.casecmp?(login.to_s)

  def accept(user:, github_login:)
    with_lock do
      next false unless open? && for_login?(github_login)

      update!(user:, accepted_at: Time.current)
      person&.update!(user:)
      Recruiter.admit!(user:, company:) if company
      true
    end
  end

  def revoke = with_lock { open? && update!(revoked_at: Time.current) }
end
