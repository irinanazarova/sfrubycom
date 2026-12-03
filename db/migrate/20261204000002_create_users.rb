class CreateUsers < ActiveRecord::Migration[8.2]
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :email, null: false, index: {unique: true}
      t.string :auth_token, index: {unique: true}
      t.boolean :admin, null: false, default: false
      t.timestamps
    end

    create_table :user_oauth_providers do |t|
      t.references :user, null: false, foreign_key: true
      t.string :provider, null: false
      t.string :uid, null: false
      t.timestamps

      t.index [:provider, :uid], unique: true
      t.index [:user_id, :provider], unique: true
    end
  end
end
