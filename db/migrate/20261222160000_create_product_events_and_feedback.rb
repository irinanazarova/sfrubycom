class CreateProductEventsAndFeedback < ActiveRecord::Migration[8.2]
  def change
    create_table :product_events do |t|
      t.string :name, null: false
      t.string :audience, null: false
      t.references :user, foreign_key: {on_delete: :nullify}, index: false
      t.references :subject, polymorphic: true
      t.date :occurred_on, null: false
      t.datetime :created_at, null: false
      t.index %i[name occurred_on]
      t.index %i[user_id occurred_on], unique: true, where: "name = 'visit'", name: "index_product_events_on_daily_visit"
    end

    create_table :feedback_themes do |t|
      t.string :title, null: false, index: {unique: true}
      t.string :status, null: false, default: "reported"
      t.timestamps
    end

    create_table :feedbacks do |t|
      t.references :user, foreign_key: {on_delete: :nullify}
      t.references :theme, foreign_key: {to_table: :feedback_themes, on_delete: :nullify}
      t.string :audience, null: false
      t.string :kind, null: false
      t.string :question
      t.text :message, null: false
      t.string :page
      t.datetime :read_at
      t.timestamps
    end

    add_column :users, :feedback_requested_at, :datetime
    reversible do |direction|
      direction.up { execute "UPDATE users SET feedback_requested_at = CURRENT_TIMESTAMP" }
    end
  end
end
