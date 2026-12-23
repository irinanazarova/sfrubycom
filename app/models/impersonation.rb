class Impersonation < ApplicationRecord
  TTL = 1.hour

  belongs_to :user
  belongs_to :organizer, class_name: "User", optional: true

  validates :organizer, presence: true, on: :create

  scope :active, ->(now = Time.current) { where(ended_at: nil, created_at: now - TTL..) }

  def stop = update!(ended_at: Time.current)
end
