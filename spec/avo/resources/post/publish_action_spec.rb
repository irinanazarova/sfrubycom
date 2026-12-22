require "rails_helper"

describe Avo::Resources::Post::PublishAction do
  subject(:action) { described_class.new }

  describe "#handle" do
    let(:draft) { create(:post, :draft) }

    it "publishes the post" do
      action.handle(query: [draft])

      expect(draft.reload).to be_published
      expect(action.response[:messages]).to include(hash_including(type: :success))
    end

    it "names the post it could not publish and why" do
      untold = create(:post, :draft, title: "No summary", summary: nil)

      action.handle(query: [draft, untold])

      expect(draft.reload).to be_published
      expect(action.response[:messages]).to include(hash_including(type: :error, body: include("No summary", "Summary can't be blank")))
    end
  end
end
