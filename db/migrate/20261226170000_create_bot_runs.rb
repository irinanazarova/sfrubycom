class CreateBotRuns < ActiveRecord::Migration[8.2]
  def change
    create_table :bot_runs do |t|
      t.string :bot, null: false
      t.string :status, null: false
      t.text :comment
      t.text :error
      t.datetime :finished_at

      t.timestamps
      t.index :created_at
    end
  end
end
