class CreateIntroductions < ActiveRecord::Migration[8.2]
  def change
    create_table :introductions do |t|
      t.references :user, null: false, foreign_key: {on_delete: :cascade}, index: false
      t.references :company, null: false, foreign_key: true
      t.references :job, foreign_key: {on_delete: :nullify}
      t.string :job_title, null: false
      t.text :note, null: false
      t.string :contact_email, null: false
      t.boolean :shares_attendance, null: false, default: false
      t.string :status, null: false, default: "requested"
      t.string :company_contact_email
      t.datetime :passed_on_at
      t.datetime :declined_at
      t.datetime :withdrawn_at
      t.datetime :outcome_requested_at
      t.string :reported_outcome
      t.datetime :outcome_reported_at
      t.timestamps
      t.index %i[user_id job_id], unique: true, where: "status IN ('requested', 'passed_on')", name: "index_introductions_on_open_user_and_job"
      t.index :status
    end
  end
end
