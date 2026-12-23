class CreateRecruiters < ActiveRecord::Migration[8.2]
  def change
    create_table :company_domains do |t|
      t.references :company, null: false, foreign_key: true
      t.string :domain, null: false, index: {unique: true}
      t.timestamps
    end

    create_table :recruiters do |t|
      t.references :user, null: false, foreign_key: {on_delete: :cascade}, index: {unique: true}
      t.references :company, null: false, foreign_key: true
      t.string :summary_frequency, null: false, default: "daily"
      t.datetime :covered_until, null: false
      t.datetime :removed_at
      t.timestamps
    end

    create_table :introduction_stage_changes do |t|
      t.references :introduction, null: false, foreign_key: {on_delete: :cascade}
      t.references :user, foreign_key: {on_delete: :nullify}
      t.string :stage, null: false
      t.datetime :created_at, null: false
    end

    add_reference :invitations, :company, foreign_key: true
    up_only { execute "UPDATE invitations SET revoked_at = CURRENT_TIMESTAMP WHERE audience = 'recruiter' AND accepted_at IS NULL AND revoked_at IS NULL" }
    add_column :introductions, :stage, :string, null: false, default: "to_review"
    add_column :introductions, :company_note, :text
  end
end
