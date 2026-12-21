class Talk::Speaker < ApplicationRecord
  self.table_name = "talk_speakers"

  belongs_to :talk
  belongs_to :person
  belongs_to :company, optional: true

  has_one_attached :sprite
  has_one_attached :share_card

  validates :person, uniqueness: {scope: :talk_id}
end
