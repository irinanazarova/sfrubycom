class ConversationGroup < ApplicationRecord
  include Revisable

  belongs_to :schedule_block

  enum :audience, ScheduleBlock::AUDIENCES.index_with(&:itself), validate: true, prefix: :for

  validates :title, presence: true
  validates :schedule_block, uniqueness: true
end
