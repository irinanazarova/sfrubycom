class CreateCheckIns < ActiveRecord::Migration[8.2]
  def change
    create_table :check_ins do |t|
      t.references :gathering, polymorphic: true, null: false, index: false
      t.string :email_digest, null: false, index: true
      t.datetime :checked_in_at, null: false
      t.timestamps
      t.index %i[gathering_type gathering_id email_digest], unique: true, name: "index_check_ins_on_gathering_and_email_digest"
    end

    add_column :conferences, :luma_id, :string
    add_index :conferences, :luma_id, unique: true

    %i[events conferences].each do |table|
      add_column table, :check_ins_attempted_at, :datetime
      add_column table, :check_ins_imported_at, :datetime
    end
  end
end
