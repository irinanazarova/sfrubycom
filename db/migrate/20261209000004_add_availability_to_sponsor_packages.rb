class AddAvailabilityToSponsorPackages < ActiveRecord::Migration[8.2]
  def change
    add_column :sponsor_packages, :slots, :integer
    add_column :sponsor_packages, :slots_claimed, :integer, null: false, default: 0
    add_column :sponsor_packages, :on_sale, :boolean, null: false, default: true
    add_check_constraint :sponsor_packages, "slots_claimed >= 0", name: "sponsor_packages_slots_claimed_not_negative"
  end
end
