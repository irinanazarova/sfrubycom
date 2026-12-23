require "rails_helper"

describe MailDeliveryJob do
  let(:arguments) { ["FeedbackMailer", "request_answers", "deliver_now"] }

  it "tries again when the mail server takes no connection" do
    allow_any_instance_of(FeedbackMailer).to receive(:request_answers).and_raise(Net::OpenTimeout)

    expect { described_class.perform_now(*arguments, params: {user: create(:user)}, args: []) }.to have_enqueued_job(described_class).once
  end
end
