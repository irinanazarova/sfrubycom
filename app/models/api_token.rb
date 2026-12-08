class ApiToken < ApplicationRecord
  PLAIN_TOKEN_PREFIX = "sfr_"
  SECRET_LENGTH = 32
  LAST_USED_RESOLUTION = 1.minute

  belongs_to :user
  has_many :revisions, dependent: :restrict_with_error

  validates :name, :token_digest, presence: true

  before_validation :generate_token, on: :create

  scope :active, -> { where(revoked_at: nil) }

  attr_reader :plain_token

  def self.authenticate(plain_token) = active.joins(:user).merge(User.admins).find_by(token_digest: digest(plain_token))

  def self.digest(plain_token) = OpenSSL::Digest::SHA256.hexdigest(plain_token.to_s)

  def revoke! = revoked? || update!(revoked_at: Time.current)

  def revoked? = revoked_at.present?

  def record_use
    update_column(:last_used_at, Time.current) unless last_used_at&.after?(LAST_USED_RESOLUTION.ago)
  end

  private

  def generate_token
    @plain_token = "#{PLAIN_TOKEN_PREFIX}#{SecureRandom.base58(SECRET_LENGTH)}"
    self.token_digest = self.class.digest(@plain_token)
  end
end
