class AddLifecycleToJobs < ActiveRecord::Migration[8.2]
  def change
    add_column :jobs, :status, :string, null: false, default: "pending_review"
    up_only { execute "UPDATE jobs SET status = 'live'" }
    add_column :jobs, :hold_reason, :text
    add_column :jobs, :archived_at, :datetime
    add_column :jobs, :archive_reason, :text
    add_reference :jobs, :replaced_by, foreign_key: {to_table: :jobs, on_delete: :nullify}
    add_index :jobs, :status
    add_index :jobs, :url

    change_column_null :jobs, :company_id, true
    change_column_null :jobs, :title, true
    change_column_null :jobs, :location, true
    change_column_null :jobs, :employment_type, true
    change_column_null :jobs, :description, true
    change_column_null :jobs, :posted_on, true
  end
end
