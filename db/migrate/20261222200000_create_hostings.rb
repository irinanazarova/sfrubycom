class CreateHostings < ActiveRecord::Migration[8.2]
  def change
    create_table :hostings do |t|
      t.references :gathering, polymorphic: true, null: false, index: false
      t.string :email_digest, null: false, index: true
      t.timestamps
      t.index %i[gathering_type gathering_id email_digest], unique: true, name: "index_hostings_on_gathering_and_email_digest"
    end

    up_only { import_past_gatherings_again }
  end

  private

  def import_past_gatherings_again
    %w[events conferences].each { execute "UPDATE #{it} SET check_ins_attempted_at = NULL, check_ins_imported_at = NULL" }
  end
end
