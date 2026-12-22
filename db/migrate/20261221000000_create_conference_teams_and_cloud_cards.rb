class CreateConferenceTeamsAndCloudCards < ActiveRecord::Migration[8.2]
  def change
    create_table :conference_teams do |t|
      t.references :conference, null: false, foreign_key: true
      t.references :company, null: false, foreign_key: true
      t.integer :attendees_count, null: false
      t.integer :cloud_cards_count, null: false, default: 0
      t.timestamps
      t.index [:conference_id, :company_id], unique: true
    end

    create_table :cloud_cards do |t|
      t.references :team, null: false, index: false, foreign_key: {to_table: :conference_teams}
      t.string :person_name, null: false
      t.string :url, null: false
      t.integer :position, null: false, default: 0
      t.timestamps
      t.index [:team_id, :url], unique: true
    end

    add_check_constraint :conference_teams, "attendees_count >= 2", name: "conference_teams_two_or_more_attendees"
  end
end
