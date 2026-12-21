class CreateNewsItems < ActiveRecord::Migration[8.2]
  def change
    create_table :news_items do |t|
      t.string :slug, null: false, index: {unique: true}
      t.date :published_on, null: false
      t.string :headline, null: false
      t.text :summary, null: false
      t.string :url, null: false
      t.string :category, null: false
      t.string :source
      t.references :company, foreign_key: true
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :news_items, [:published_on, :position]

    create_table :news_item_reactions do |t|
      t.references :news_item, null: false, foreign_key: true
      t.string :title, null: false
      t.string :author, null: false
      t.string :url, null: false
      t.integer :position, null: false, default: 0
      t.timestamps
    end
  end
end
