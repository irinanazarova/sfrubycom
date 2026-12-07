class CreateCompanies < ActiveRecord::Migration[8.2]
  FUNDING_STAGES = %w[pre_seed seed series_a series_b series_c_plus bootstrapped public acquired pe_owned].freeze
  GROWTH_STAGES = %w[seed early growth large].freeze

  def change
    create_table :companies do |t|
      t.string :slug, null: false, index: {unique: true}
      t.string :name, null: false
      t.string :url
      t.boolean :ruby_product, null: false, default: false
      t.boolean :yc, null: false, default: false
      t.text :description
      t.integer :founded_year
      t.string :funding_stage
      t.string :funding
      t.string :funding_url
      t.bigint :valuation_usd
      t.string :valuation_url
      t.string :news
      t.string :news_url
      t.string :demo_youtube_id
      t.string :industry
      t.string :growth_stage
      t.timestamps
      t.check_constraint "funding_stage IN (#{FUNDING_STAGES.map { "'#{it}'" }.join(", ")})", name: "companies_funding_stage"
      t.check_constraint "growth_stage IN (#{GROWTH_STAGES.map { "'#{it}'" }.join(", ")})", name: "companies_growth_stage"
    end

    create_table :company_aliases do |t|
      t.references :company, null: false, foreign_key: true
      t.string :name, null: false, index: {unique: true}
      t.timestamps
    end
  end
end
