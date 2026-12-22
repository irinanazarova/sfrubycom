class AddReviewSuggestionToJobs < ActiveRecord::Migration[8.2]
  def change
    change_table :jobs, bulk: true do |t|
      t.string :suggested_decision
      t.text :suggested_reason
      t.datetime :review_attempted_at
    end
  end
end
