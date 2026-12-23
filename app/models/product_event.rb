class ProductEvent < ApplicationRecord
  include AudienceRecordable

  NAMES = %w[visit apply_click candidate_view].freeze

  belongs_to :subject, polymorphic: true, optional: true

  attribute :occurred_on, default: -> { today }

  validates :name, inclusion: {in: NAMES}
  validates :occurred_on, presence: true

  scope :visits, -> { where(name: "visit") }
  scope :candidate_views, -> { where(name: "candidate_view") }
  scope :apply_clicks, -> { where(name: "apply_click") }

  def self.today = Time.current.in_time_zone(AppConfig.time_zone).to_date

  def self.record_visit(user)
    visit = {name: "visit", user_id: user.id, occurred_on: today}
    insert({**visit, audience: user.audience, created_at: Time.current}) unless exists?(visit)
  end
end
