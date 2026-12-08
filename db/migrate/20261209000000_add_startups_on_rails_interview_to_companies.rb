class AddStartupsOnRailsInterviewToCompanies < ActiveRecord::Migration[8.2]
  def change
    add_column :companies, :startups_on_rails_interview, :boolean, default: false, null: false
  end
end
