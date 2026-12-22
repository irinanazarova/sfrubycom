class CreateTicketTiers < ActiveRecord::Migration[8.2]
  def change
    create_table :ticket_tiers do |t|
      t.references :conference, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :price_usd, null: false
      t.date :ends_on
      t.boolean :on_sale, null: false, default: true
      t.integer :position, null: false, default: 0
      t.timestamps
      t.index [:conference_id, :name], unique: true
      t.check_constraint "price_usd > 0", name: "ticket_tiers_price_usd_positive"
    end
  end
end
