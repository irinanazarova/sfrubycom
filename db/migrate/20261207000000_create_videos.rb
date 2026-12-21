class CreateVideos < ActiveRecord::Migration[8.2]
  def change
    create_table :videos do |t|
      t.string :youtube_id, null: false, index: {unique: true}
      t.string :title, null: false
      t.date :recorded_on, null: false
      t.integer :position, null: false, default: 0
      t.references :event, foreign_key: true
      t.references :conference, foreign_key: true
      t.string :series
      t.string :presenter_name
      t.string :presenter_role
      t.references :presenter_company, foreign_key: {to_table: :companies}
      t.string :interviewer_name
      t.text :description
      t.text :summary
      t.timestamps
    end

    create_table :video_chapters do |t|
      t.references :video, null: false, foreign_key: true
      t.references :talk, null: false, foreign_key: true, index: {unique: true}
      t.integer :position, null: false, default: 0
      t.integer :start_second
      t.boolean :open_mic, null: false, default: false
      t.text :summary
      t.timestamps
      t.check_constraint "start_second >= 0", name: "video_chapters_start_second_not_negative"
    end
  end
end
