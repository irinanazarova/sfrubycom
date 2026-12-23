class AddRecruiterChangesToJobs < ActiveRecord::Migration[8.2]
  def change
    add_column :jobs, :ruby_requirement, :string
    add_reference :revisions, :user, foreign_key: {on_delete: :nullify}
  end
end
