class CreateApiTokensAndRevisions < ActiveRecord::Migration[8.2]
  def change
    create_table :api_tokens do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :token_digest, null: false, index: {unique: true}
      t.datetime :last_used_at
      t.datetime :revoked_at
      t.timestamps
    end

    create_table :revisions do |t|
      t.references :record, polymorphic: true, null: false
      t.references :api_token, null: false, foreign_key: true
      t.string :action, null: false
      t.json :changeset, null: false, default: {}
      t.datetime :created_at, null: false
    end
  end
end
