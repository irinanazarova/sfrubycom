class Introduction::StageChange < ApplicationRecord
  belongs_to :introduction
  belongs_to :user, optional: true

  validates :stage, inclusion: {in: ->(_) { Introduction::STAGES }}
end
