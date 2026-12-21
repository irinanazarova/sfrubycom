class AddDurationSecondsToVideos < ActiveRecord::Migration[8.2]
  def change
    add_column :videos, :duration_seconds, :integer
    add_check_constraint :videos, "duration_seconds > 0", name: "videos_duration_seconds_positive"
  end
end
