class AddTrackingQueryToJobs < ActiveRecord::Migration[8.2]
  def change
    add_column :jobs, :tracking_query, :string
  end
end
