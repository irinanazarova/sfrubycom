require "rails_helper"

describe ProductReviewEmailJob do
  it "sends the review to organizers only" do
    organizer = create(:user, :admin)
    create(:user)
    create(:feedback, theme: create(:feedback_theme, title: "Salary on each job"))

    perform_enqueued_jobs { described_class.perform_now }

    mail = ActionMailer::Base.deliveries.sole
    expect(mail.to).to eq([organizer.email])
    expect(mail.text_part.body.decoded).to include("Salary on each job (1)", "Read 1 new message")
  end
end
