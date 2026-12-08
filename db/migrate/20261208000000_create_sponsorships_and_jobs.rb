class CreateSponsorshipsAndJobs < ActiveRecord::Migration[8.2]
  def change
    create_table :sponsor_tiers do |t|
      t.references :conference, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :position, null: false, default: 0
      t.boolean :job_board, null: false, default: false
      t.timestamps
      t.index [:conference_id, :name], unique: true
    end

    create_table :sponsorships do |t|
      t.references :sponsor_tier, null: false, foreign_key: true
      t.references :company, null: false, foreign_key: true
      t.integer :position, null: false, default: 0
      t.timestamps
      t.index [:sponsor_tier_id, :company_id], unique: true
    end

    create_table :jobs do |t|
      t.references :company, null: false, foreign_key: true
      t.string :slug, null: false, index: {unique: true}
      t.string :title, null: false
      t.string :location, null: false
      t.string :employment_type, null: false
      t.string :salary
      t.text :description, null: false
      t.json :chips, null: false, default: []
      t.string :url, null: false
      t.date :posted_on, null: false
      t.boolean :entry_level
      t.boolean :featured, null: false, default: false
      t.timestamps
    end
  end
end
