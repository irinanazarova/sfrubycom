class User::Email < ApplicationRecord
  CONFIRMATION_TTL = 1.day

  belongs_to :user

  generates_token_for(:confirmation, expires_in: CONFIRMATION_TTL) { confirmed_at }

  normalizes :email, with: -> { User.normalize_value_for(:email, it) }

  validates :email, format: {with: URI::MailTo::EMAIL_REGEXP}, uniqueness: {scope: :user_id}
  validate :not_confirmed_elsewhere, if: :confirmed?

  scope :confirmed, -> { where.not(confirmed_at: nil) }

  def confirmed? = confirmed_at.present?

  def confirm = confirmed? || update(confirmed_at: Time.current)

  private

  def not_confirmed_elsewhere
    owner = User.with_confirmed_address(email)
    errors.add(:email, :taken) if owner && (owner != user || owner.email == email)
  end
end
