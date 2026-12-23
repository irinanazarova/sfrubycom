class ProductEvent < ApplicationRecord
  NAMES = %w[visit apply_click].freeze

  belongs_to :user, optional: true
  belongs_to :subject, polymorphic: true, optional: true

  attribute :occurred_on, default: -> { today }

  enum :audience, User::AUDIENCES.index_with(&:itself), validate: true

  before_validation(on: :create) { self.audience = user.audience if user }

  validates :name, inclusion: {in: NAMES}
  validates :occurred_on, presence: true

  def self.today = Time.current.in_time_zone(AppConfig.time_zone).to_date

  def self.record_visit(user)
    visit = {name: "visit", user_id: user.id, occurred_on: today}
    insert({**visit, audience: user.audience, created_at: Time.current}) unless exists?(visit)
  end
end
