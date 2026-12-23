require "rails_helper"

describe MailDeliveryJob do
  let(:arguments) { ["FeedbackMailer", "request_answers", "deliver_now"] }

  it "drops the mail of a deleted record" do
    subscription = create(:blog_subscription)
    PostMailer.with(post: create(:post), subscription:).published.deliver_later
    subscription.destroy!

    expect { perform_enqueued_jobs }.not_to change(ActionMailer::Base.deliveries, :count)
  end

  it "keeps the mail when the database does not answer" do
    PostMailer.with(post: create(:post), subscription: create(:blog_subscription)).published.deliver_later
    allow(GlobalID::Locator).to receive(:fetch).and_raise(ActiveRecord::ConnectionTimeoutError)

    expect { perform_enqueued_jobs }.to raise_error(ActiveJob::DeserializationError)
  end

  it "keeps addresses out of the log" do
    expect(described_class.log_arguments).to be(false)
  end

  it "tries again when the mail server takes no connection" do
    allow_any_instance_of(FeedbackMailer).to receive(:request_answers).and_raise(Net::OpenTimeout)

    expect { described_class.perform_now(*arguments, params: {user: create(:user)}, args: []) }.to have_enqueued_job(described_class).once
  end
end
