class CreateJobMarksAndAlerts < ActiveRecord::Migration[8.2]
  def change
    add_column :jobs, :live_at, :datetime
    add_index :jobs, :live_at
    reversible do |direction|
      direction.up { execute "UPDATE jobs SET live_at = created_at WHERE status = 'live'" }
    end

    create_table :job_marks do |t|
      t.references :user, null: false, foreign_key: {on_delete: :cascade}, index: false
      t.references :job, null: false, foreign_key: {on_delete: :cascade}
      t.string :kind, null: false
      t.timestamps
      t.index %i[user_id job_id kind], unique: true
    end

    create_table :job_alerts do |t|
      t.references :user, null: false, foreign_key: {on_delete: :cascade}, index: false
      t.string :board_query, null: false
      t.datetime :covered_until, null: false
      t.timestamps
      t.index %i[user_id board_query], unique: true
    end
  end
end
