require "rails_helper"

describe PostPolicy do
  subject { policy.apply_scope(Post.all, type: :active_record_relation) }

  let(:user) { nil }
  let(:context) { {user:} }

  let_it_be(:published) { create(:post) }
  let_it_be(:draft) { create(:post, :draft) }
  let_it_be(:scheduled) { create(:post, published_at: 1.day.from_now) }

  it "gives a guest the published posts" do
    is_expected.to contain_exactly(published)
  end

  context "with a user" do
    let(:user) { create(:user) }

    it { is_expected.to contain_exactly(published) }
  end

  context "with an organizer" do
    let(:user) { create(:user, :admin) }

    it { is_expected.to contain_exactly(published, draft, scheduled) }
  end
end
