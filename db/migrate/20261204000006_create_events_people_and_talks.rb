class CreateEventsPeopleAndTalks < ActiveRecord::Migration[8.2]
  EVENT_KINDS = %w[meetup workshop hackathon social community].freeze
  TALK_KINDS = %w[keynote talk lightning workshop panel demo].freeze

  def change
    create_table :events do |t|
      t.string :luma_id, null: false, index: {unique: true}
      t.string :luma_url, null: false, index: {unique: true}
      t.string :name, null: false
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.string :time_zone, null: false
      t.string :venue
      t.string :address
      t.string :cover_url
      t.boolean :registration_open, null: false, default: false
      t.integer :spots_remaining
      t.string :kind, null: false
      t.references :host_company, foreign_key: {to_table: :companies}
      t.references :conference, foreign_key: true
      t.boolean :featured, null: false, default: false
      t.timestamps
      t.check_constraint "ends_at >= starts_at", name: "events_ends_after_start"
      t.check_constraint "kind IN (#{EVENT_KINDS.map { "'#{it}'" }.join(", ")})", name: "events_kind"
    end

    create_table :people do |t|
      t.string :slug, null: false, index: {unique: true}
      t.string :name, null: false
      t.json :socials, null: false, default: []
      t.timestamps
    end

    create_table :talks do |t|
      t.string :slug, null: false, index: {unique: true}
      t.string :title, null: false
      t.string :kind, null: false
      t.text :description
      t.string :cfp_id, index: {unique: true}
      t.string :cfp_title
      t.text :cfp_abstract
      t.references :conference, foreign_key: true
      t.references :event, foreign_key: true
      t.references :company, foreign_key: true
      t.timestamps
      t.check_constraint "kind IN (#{TALK_KINDS.map { "'#{it}'" }.join(", ")})", name: "talks_kind"
      t.check_constraint "conference_id IS NOT NULL OR event_id IS NOT NULL", name: "talks_held_somewhere"
    end

    create_table :talk_speakers do |t|
      t.references :talk, null: false, foreign_key: true
      t.references :person, null: false, foreign_key: true
      t.references :company, foreign_key: true
      t.string :role
      t.text :bio
      t.integer :position, null: false, default: 0
      t.timestamps
      t.index [:talk_id, :person_id], unique: true
    end
  end
end
