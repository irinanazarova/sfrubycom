class CreateImpersonations < ActiveRecord::Migration[8.2]
  def change
    create_table :impersonations do |t|
      t.references :user, null: false, foreign_key: true
      t.references :organizer, foreign_key: {to_table: :users}
      t.string :organizer_name, null: false
      t.datetime :ended_at
      t.timestamps
    end
  end
end
