class AddSponsorPackagesAndWallDisplay < ActiveRecord::Migration[8.2]
  def change
    create_table :sponsor_packages do |t|
      t.references :conference, null: false, foreign_key: true
      t.string :name, null: false
      t.string :emoji
      t.integer :price_usd
      t.string :payment_url
      t.text :summary, null: false
      t.string :badge
      t.boolean :featured, null: false, default: false
      t.json :benefits, null: false, default: []
      t.integer :position, null: false, default: 0
      t.timestamps
      t.index [:conference_id, :name], unique: true
    end

    add_column :sponsor_tiers, :logo_size, :string, null: false, default: "md"
    add_column :sponsor_tiers, :heading_tone, :string, null: false, default: "accent"
    add_column :sponsor_tiers, :shares_row, :boolean, null: false, default: false
    add_column :sponsor_tiers, :organizers, :boolean, null: false, default: false
    add_column :companies, :logo_shape, :string
    add_check_constraint :sponsor_tiers, "logo_size IN ('xl', 'lg', 'md', 'sm', 'xs')", name: "sponsor_tiers_logo_size"
    add_check_constraint :sponsor_tiers, "heading_tone IN ('accent', 'community', 'emerald', 'muted')", name: "sponsor_tiers_heading_tone"
    add_check_constraint :companies, "logo_shape IN ('wide', 'tall')", name: "companies_logo_shape"
  end
end
