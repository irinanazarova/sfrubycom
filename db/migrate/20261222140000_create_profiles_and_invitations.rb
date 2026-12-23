class CreateProfilesAndInvitations < ActiveRecord::Migration[8.2]
  def change
    add_column :users, :audience, :string, null: false, default: "engineer"
    add_reference :people, :user, foreign_key: {on_delete: :nullify}

    create_table :user_profiles do |t|
      t.references :user, null: false, foreign_key: {on_delete: :cascade}, index: {unique: true}
      t.string :handle, collation: "NOCASE", index: {unique: true}
      t.string :headline
      t.string :location
      t.text :bio
      t.string :website_url
      t.string :linkedin_url
      t.boolean :published, null: false, default: false
      t.boolean :shows_attendance, null: false, default: false
      t.timestamps
      t.check_constraint "NOT published OR handle IS NOT NULL", name: "user_profiles_published_with_handle"
    end

    create_table :user_emails do |t|
      t.references :user, null: false, foreign_key: {on_delete: :cascade}, index: false
      t.string :email, null: false
      t.datetime :confirmed_at
      t.timestamps
      t.index %i[user_id email], unique: true
      t.index :email, unique: true, where: "confirmed_at IS NOT NULL", name: "index_user_emails_on_confirmed_email"
    end

    create_table :invitations do |t|
      t.string :code, null: false, index: {unique: true}
      t.string :name, null: false
      t.string :audience, null: false, default: "engineer"
      t.string :github_login, collation: "NOCASE"
      t.references :person, foreign_key: {on_delete: :nullify}
      t.references :user, foreign_key: {on_delete: :nullify}
      t.datetime :expires_at, null: false
      t.datetime :accepted_at
      t.datetime :revoked_at
      t.timestamps
      t.check_constraint "person_id IS NULL OR github_login IS NOT NULL", name: "invitations_person_with_github_login"
    end

    add_column :revisions, :author_name, :string
    reversible do |direction|
      direction.up { execute "UPDATE revisions SET author_name = (SELECT name FROM api_tokens WHERE api_tokens.id = revisions.api_token_id)" }
    end
    change_column_null :revisions, :author_name, false
    change_column_null :revisions, :api_token_id, true
  end
end
