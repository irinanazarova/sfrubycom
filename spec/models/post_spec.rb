require "rails_helper"

describe Post do
  describe "#slug" do
    it "comes from the title and stays when the title changes" do
      post = create(:post, title: "SF Ruby 2026 Wrapped")
      post.update!(title: "Our 2026")

      expect(post.slug).to eq("sf-ruby-2026-wrapped")
    end
  end

  describe "#publish" do
    it "dates a draft" do
      post = create(:post, :draft)

      expect { post.publish }.to change(post, :published?).from(false).to(true)
    end

    it "refuses a post with no summary" do
      post = create(:post, :draft, summary: nil)

      expect(post.publish).to be(false)
      expect(post.reload).not_to be_published
    end

    it "keeps the date of a published post" do
      post = create(:post)

      expect { post.publish }.not_to change(post, :published_at)
    end
  end

  describe ".readable_by" do
    let_it_be(:published) { create(:post) }
    let_it_be(:draft) { create(:post, :draft) }
    let_it_be(:scheduled) { create(:post, published_at: 1.day.from_now) }

    it "shows drafts and scheduled posts only to organizers" do
      expect(described_class.readable_by(nil)).to contain_exactly(published)
      expect(described_class.readable_by(build(:user))).to contain_exactly(published)
      expect(described_class.readable_by(build(:user, admin: true))).to contain_exactly(published, draft, scheduled)
    end
  end
end
