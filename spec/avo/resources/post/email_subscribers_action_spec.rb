require "rails_helper"

describe Avo::Resources::Post::EmailSubscribersAction do
  subject(:action) { described_class.new }

  describe "#handle" do
    let(:post) { create(:post) }

    it "emails each post once" do
      expect { 2.times { described_class.new.handle(query: [post]) } }.to have_enqueued_job(PostEmailJob).with(post).once
      expect(post.reload.emailed_at).to be_present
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
