class Impersonation < ApplicationRecord
  TTL = 1.hour

  belongs_to :user
  belongs_to :organizer, class_name: "User", optional: true

  before_validation(on: :create) { self.organizer_name = organizer&.name }

  validates :organizer, presence: true, on: :create
  validates :organizer_name, presence: true

  scope :active, ->(now = Time.current) { where(ended_at: nil, created_at: now - TTL..) }

  def stop = update!(ended_at: Time.current)
end
