require "rails_helper"

describe User::Profile do
  describe ".claim_handle!" do
    let(:user) { create(:user) }

    it "takes a released GitHub login from the profile that held it, and hides that profile" do
      former = create(:user_profile, :published, handle: "ada")

      described_class.claim_handle!(user:, handle: "Ada")

      expect(user.reload.profile.handle).to eq("Ada")
      expect(former.reload).to have_attributes(handle: nil, published: false)
    end

    it "keeps the profile when the person renames their GitHub account" do
      profile = create(:user_profile, :published, user:, handle: "ada")

      described_class.claim_handle!(user:, handle: "ada-lovelace")

      expect(profile.reload).to have_attributes(handle: "ada-lovelace", published: true)
    end
  end

  it "cannot be public without a handle" do
    expect(build(:user_profile, :published, handle: nil)).to be_invalid
  end

  it "completes a link and refuses one that is not on LinkedIn" do
    expect(build(:user_profile, linkedin_url: "www.linkedin.com/in/ada").linkedin_url).to eq("https://www.linkedin.com/in/ada")
    expect(build(:user_profile, linkedin_url: "https://linkedin.com.example.com/in/ada")).to be_invalid
    expect(build(:user_profile, website_url: "javascript:alert(1)")).to be_invalid
  end
end
