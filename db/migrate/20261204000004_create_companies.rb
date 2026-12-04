class CreateCompanies < ActiveRecord::Migration[8.2]
  def change
    create_table :companies do |t|
      t.string :slug, null: false, index: {unique: true}
      t.string :name, null: false
      t.string :url, null: false
      t.boolean :startup, null: false, default: false
      t.text :description
      t.integer :founded_year
      t.string :funding
      t.string :funding_url
      t.bigint :valuation_usd
      t.string :valuation_url
      t.string :news
      t.string :news_url
      t.boolean :yc, null: false, default: false
      t.string :demo_youtube_id
      t.timestamps
    end
  end
end
