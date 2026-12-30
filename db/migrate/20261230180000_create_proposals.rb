class CreateProposals < ActiveRecord::Migration[8.2]
  def change
    create_table :proposals do |t|
      t.references :user, null: false, foreign_key: {on_delete: :cascade}
      t.string :speaker_name, null: false
      t.string :company_name
      t.string :title, null: false
      t.text :description, null: false
      t.integer :duration_minutes, null: false
      t.json :links, null: false, default: []
      t.boolean :open_to_later_dates, null: false, default: false
      t.datetime :withdrawn_at

      t.timestamps
      t.check_constraint "duration_minutes IN (10, 20, 30)", name: "proposals_duration_minutes"
    end

    create_table :proposal_offered_dates do |t|
      t.references :proposal, null: false, foreign_key: {on_delete: :cascade}, index: false
      t.references :event, null: false, foreign_key: {on_delete: :cascade}

      t.timestamps
      t.index %i[proposal_id event_id], unique: true
    end

    create_table :proposal_drafts do |t|
      t.json :content, null: false

      t.timestamps
      t.index :created_at
    end
  end
end
