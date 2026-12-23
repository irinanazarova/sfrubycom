require "rails_helper"

describe User::ProfilePolicy do
  subject { policy.apply_scope(User::Profile.all, type: :active_record_relation) }

  let(:user) { nil }
  let(:context) { {user:} }
  let!(:public_profile) { create(:user_profile, :published) }
  let!(:private_profile) { create(:user_profile) }

  it "gives a guest the public profiles" do
    is_expected.to contain_exactly(public_profile)
  end

  context "with the owner of a profile that is not public" do
    let(:user) { private_profile.user }

    it { is_expected.to contain_exactly(public_profile, private_profile) }
  end
end
