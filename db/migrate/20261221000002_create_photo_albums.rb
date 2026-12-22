class CreatePhotoAlbums < ActiveRecord::Migration[8.2]
  def change
    create_table :photo_albums do |t|
      t.string :slug, null: false, index: {unique: true}
      t.string :title, null: false
      t.text :description
      t.string :author
      t.references :conference, foreign_key: true
      t.references :event, foreign_key: true
      t.boolean :featured, null: false, default: false
      t.json :photo_urls, null: false, default: []
      t.integer :position, null: false, default: 0
      t.timestamps
    end
  end
end
