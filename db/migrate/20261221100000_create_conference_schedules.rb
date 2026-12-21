class CreateConferenceSchedules < ActiveRecord::Migration[8.2]
  def change
    create_table :conference_days do |t|
      t.references :conference, null: false, foreign_key: true
      t.date :date, null: false
      t.string :theme
      t.text :tagline
      t.json :links, null: false, default: []
      t.timestamps
      t.index [:conference_id, :date], unique: true
    end

    create_table :schedule_blocks do |t|
      t.references :conference, null: false, foreign_key: true
      t.string :kind, null: false
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.string :audience
      t.string :track
      t.string :title
      t.string :location
      t.text :description
      t.string :url
      t.string :host_name
      t.timestamps
      t.index [:conference_id, :starts_at]
      t.check_constraint "ends_at >= starts_at", name: "schedule_blocks_ends_after_start"
      t.check_constraint "kind IN ('doors', 'welcome', 'break', 'lunch', 'keynote', 'talks', 'event')", name: "schedule_blocks_kind"
      t.check_constraint "audience IN ('everyone', 'small_teams', 'big_teams')", name: "schedule_blocks_audience"
      t.check_constraint "track IN ('main', 'blackbox', 'workshop')", name: "schedule_blocks_track"
    end

    create_table :schedule_block_slots do |t|
      t.references :schedule_block, null: false, foreign_key: true
      t.references :talk, null: false, foreign_key: true, index: {unique: true}
      t.datetime :starts_at, null: false
      t.integer :position, null: false, default: 0
      t.timestamps
    end

    create_table :conversation_groups do |t|
      t.references :schedule_block, null: false, foreign_key: true, index: {unique: true}
      t.string :audience, null: false
      t.string :title, null: false
      t.json :host_names, null: false, default: []
      t.timestamps
      t.check_constraint "audience IN ('everyone', 'small_teams', 'big_teams')", name: "conversation_groups_audience"
    end

    create_table :conference_crew_members do |t|
      t.references :conference, null: false, foreign_key: true
      t.references :person, null: false, foreign_key: true
      t.string :role, null: false
      t.string :cloud_card_url
      t.timestamps
      t.index [:conference_id, :person_id], unique: true
      t.check_constraint "role IN ('organizer', 'volunteer')", name: "conference_crew_members_role"
    end

    add_column :videos, :duration_seconds, :integer
  end
end
