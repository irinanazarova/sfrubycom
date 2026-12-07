class CreateVideos < ActiveRecord::Migration[8.2]
  def change
    create_table :videos do |t|
      t.string :youtube_id, null: false, index: {unique: true}
      t.string :title, null: false
      t.references :event, foreign_key: true
      t.timestamps
    end

    create_table :video_chapters do |t|
      t.references :video, null: false, foreign_key: true
      t.references :talk, null: false, foreign_key: true, index: {unique: true}
      t.integer :position, null: false, default: 0
      t.integer :start_second
      t.timestamps
      t.check_constraint "start_second >= 0", name: "video_chapters_start_second_not_negative"
    end
  end
end
