class CloudCard < ApplicationRecord
  include Revisable

  DAILY_CROWD_SIZE = 48

  belongs_to :team, class_name: "Conference::Team", counter_cache: true

  has_one_attached :sprite

  validates :person_name, presence: true
  validates :url, presence: true, uniqueness: {scope: :team_id}, format: {with: HTTPS_URL}

  def self.daily_crowd(date)
    ids_with_sprite = where.associated(:sprite_attachment).order(:id).ids
    where(id: ids_with_sprite.sample(DAILY_CROWD_SIZE, random: Random.new(date.jd)))
  end
end
