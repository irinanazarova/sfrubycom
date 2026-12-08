require "rails_helper"

describe Revisable do
  let(:api_token) { create(:api_token) }

  describe "#save_with_revision" do
    it "records a new record and a change with the token that made them" do
      company = build(:company, name: "Acme")

      expect(company.save_with_revision(api_token:)).to be(true)
      company.name = "Acme Corp"
      company.save_with_revision(api_token:)

      expect(company.revisions.newest_first.map { it.slice(:action, :api_token) }).to eq([
        {"action" => "update", "api_token" => api_token}, {"action" => "create", "api_token" => api_token}
      ])
      expect(company.revisions.newest_first.first.changeset).to eq("name" => ["Acme", "Acme Corp"])
      expect { company.destroy! }.not_to change(Revision, :count)
    end

    it "records nothing when nothing changed or the record is invalid" do
      company = create(:company)

      expect(company.save_with_revision(api_token:)).to be(true)
      company.slug = "Not A Slug"

      expect(company.save_with_revision(api_token:)).to be(false)
      expect(Revision.count).to eq(0)
    end
  end
end
