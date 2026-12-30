class CreateBlogSubscriptions < ActiveRecord::Migration[8.2]
  def change
    create_table :blog_subscriptions do |t|
      t.string :email, null: false, index: {unique: true}

      t.timestamps
    end

    add_column :posts, :emailed_at, :datetime
  end
end
