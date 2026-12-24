class Style2025SponsorTiers < ActiveRecord::Migration[8.2]
  LOOKS = {
    "Pickaxe%" => {logo_size: "xl"},
    "Ruby" => {logo_size: "lg"},
    "Emerald" => {heading_tone: "emerald"},
    "Travel" => {logo_size: "sm", heading_tone: "muted", shares_row: true},
    "Post Production" => {shares_row: true},
    "Community" => {heading_tone: "community", shares_row: true}
  }.freeze
  UNSTYLED = {logo_size: "md", heading_tone: "accent", shares_row: false}.freeze

  class Conference < ActiveRecord::Base
    self.table_name = "conferences"
  end

  class SponsorTier < ActiveRecord::Base
    self.table_name = "sponsor_tiers"
  end

  def up
    LOOKS.each { |name, look| tiers_2025.where("name LIKE ?", name).update_all(look) }
  end

  def down
    tiers_2025.update_all(UNSTYLED)
  end

  private

  def tiers_2025 = SponsorTier.where(conference_id: Conference.where(year: 2025).select(:id))
end
