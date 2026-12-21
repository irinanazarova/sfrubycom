class CreateJobBoards < ActiveRecord::Migration[8.2]
  def change
    create_table :job_boards do |t|
      t.string :kind, null: false
      t.string :org, null: false
      t.references :company, foreign_key: {on_delete: :nullify}
      t.text :evidence
      t.datetime :scanned_at
      t.datetime :failed_at
      t.timestamps
    end
    add_index :job_boards, [:kind, :org], unique: true

    add_column :jobs, :board_posting_id, :string
    add_column :jobs, :gone_from_board_at, :datetime
    add_index :jobs, :board_posting_id
  end
end
