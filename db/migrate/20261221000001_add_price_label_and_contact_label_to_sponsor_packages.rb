class AddPriceLabelAndContactLabelToSponsorPackages < ActiveRecord::Migration[8.2]
  def change
    add_column :sponsor_packages, :price_label, :string
    add_column :sponsor_packages, :contact_label, :string
  end
end
