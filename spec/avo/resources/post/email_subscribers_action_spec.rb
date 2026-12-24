require "rails_helper"

describe Avo::Resources::Post::EmailSubscribersAction do
  subject(:action) { described_class.new }

  describe "#handle" do
    let(:post) { create(:post) }

    it "emails a public post" do
      expect { action.handle(query: [post]) }.to have_enqueued_job(PostEmailJob).with(post)
    end

    it "does not email a post again" do
      expect { action.handle(query: [create(:post, emailed_at: 1.day.ago)]) }.not_to have_enqueued_job
      expect(action.response[:messages]).to include(hash_including(type: :error))
    end

    it "sends no draft" do
      expect { action.handle(query: [create(:post, :draft)]) }.not_to have_enqueued_job
      expect(action.response[:messages]).to include(hash_including(type: :error))
    end

    it "sends nothing when several posts are selected" do
      expect { action.handle(query: [post, create(:post)]) }.not_to have_enqueued_job
    end
  end
end
