class CreateHostProfiles < ActiveRecord::Migration[8.2]
  def change
    create_table :host_profiles do |t|
      t.references :company, null: false, foreign_key: true, index: {unique: true}
      t.string :summary, null: false
      t.string :ruby_connection
      t.string :tag
      t.string :founders
      t.string :leadership
      t.text :product
      t.text :history
      t.text :ruby_ecosystem
      t.string :ruby_source_url
      t.string :ruby_source_label
      t.timestamps
    end

    create_table :open_source_projects do |t|
      t.references :company, null: false, foreign_key: true
      t.string :name, null: false
      t.string :url, null: false
      t.string :description
      t.integer :position, null: false, default: 0
      t.timestamps
      t.index [:company_id, :name], unique: true
    end
  end
end
