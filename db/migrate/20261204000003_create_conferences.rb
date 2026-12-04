class CreateConferences < ActiveRecord::Migration[8.2]
  def change
    create_table :conferences do |t|
      t.integer :year, null: false, index: {unique: true}
      t.string :name, null: false
      t.date :starts_on, null: false
      t.date :ends_on, null: false
      t.string :time_zone, null: false, default: "America/Los_Angeles"
      t.string :venue, null: false
      t.string :luma_url, null: false
      t.timestamps
    end
  end
end
