class CreatePostsAndRepositories < ActiveRecord::Migration[8.2]
  def change
    create_table :posts do |t|
      t.string :slug, null: false, index: {unique: true}
      t.string :title, null: false
      t.text :summary
      t.text :body, null: false
      t.string :look, null: false, default: "article"
      t.datetime :published_at, index: true
      t.references :author, null: false, foreign_key: {to_table: :people}
      t.references :event, foreign_key: true
      t.timestamps
    end

    create_table :repositories do |t|
      t.string :full_name, null: false, collation: "NOCASE", index: {unique: true}
      t.text :description
      t.string :language
      t.integer :stars_count, null: false
      t.datetime :synced_at, null: false
      t.timestamps
    end
  end
end
