require "rails_helper"

describe Job::Suggestion do
  subject(:suggestion) { described_class.new(attributes) }

  let(:attributes) do
    {decision: "approve", reason: "Series A, San Francisco", location: "San Francisco, CA", salary: "$180K - $220K", employment_type: "Full-time",
     description: "Acme builds payroll on Rails.", chips: ["Backend", "Hotwire"], entry_level: false, industry: nil}
  end

  describe "#valid?" do
    specify { is_expected.to be_valid }

    it "asks a role to approve or hold for its listing, and a role to archive only for the reason" do
      expect(described_class.new(decision: "hold", reason: "Series D")).not_to be_valid
      expect(described_class.new(decision: "archive", reason: "No Ruby in the stack")).to be_valid
    end

    it "takes only the known decisions, employment types and chips" do
      expect(described_class.new(**attributes, decision: "publish")).not_to be_valid
      expect(described_class.new(**attributes, employment_type: "Volunteer")).not_to be_valid
      expect(described_class.new(**attributes, chips: ["Rust"])).not_to be_valid
    end

    it "takes no role outside California and the remote US" do
      expect(described_class.new(**attributes, location: "New York, NY")).not_to be_valid
    end

    it "takes no link in a text of the listing, which a posting could smuggle in" do
      expect(described_class.new(**attributes, description: "Apply at https://spam.example.com")).not_to be_valid
      expect(described_class.new(**attributes, location: "San Francisco, CA. Apply at https://spam.example.com")).not_to be_valid
      expect(described_class.new(**attributes, salary: "See www.spam.example.com")).not_to be_valid
    end

    it "takes no text longer than its place on the card or in the admin" do
      expect(described_class.new(**attributes, location: "San Francisco, CA".ljust(described_class::MAX_LOCATION_LENGTH + 1, "a"))).not_to be_valid
      expect(described_class.new(**attributes, salary: "1" * (described_class::MAX_SALARY_LENGTH + 1))).not_to be_valid
      expect(described_class.new(**attributes, reason: "a" * (described_class::MAX_REASON_LENGTH + 1))).not_to be_valid
      expect(described_class.new(**attributes, description: "a" * (described_class::MAX_DESCRIPTION_LENGTH + 1))).not_to be_valid
    end
  end

  describe "#listing" do
    it "has the fields of the listing for a role to approve or hold, and none for a role to archive" do
      expect(suggestion.listing).to include("location" => "San Francisco, CA", "chips" => ["Backend", "Hotwire"])
      expect(described_class.new(**attributes, decision: "archive").listing).to be_empty
    end

    it "sets the entry level only when it is true, so the title keeps deciding the rest" do
      expect(suggestion.listing).to include("entry_level" => nil)
      expect(described_class.new(**attributes, entry_level: true).listing).to include("entry_level" => true)
    end

    it "writes the words of a vocabulary as the vocabulary does, since the API does not guarantee their case" do
      attributes.merge!(chips: ["product eng", "Backend", "BACKEND"], employment_type: "full-time")

      expect(suggestion.listing).to include("chips" => ["Product Eng", "Backend"], "employment_type" => "Full-time")
    end

    it "keeps the first chips when there are too many" do
      attributes[:chips] = Job::CHIPS.first(described_class::MAX_CHIPS + 1)

      expect(suggestion.listing["chips"]).to eq(Job::CHIPS.first(described_class::MAX_CHIPS))
    end

    it "puts a comma for an em dash, which the site copy does not use" do
      attributes[:description] = "Acme builds payroll — on Rails."

      expect(suggestion.listing["description"]).to eq("Acme builds payroll, on Rails.")
    end
  end

  describe "#industry" do
    it "is an industry of the job board's filter or nothing" do
      create(:company, industry: "AI / Dev Tools")

      expect(described_class.new(industry: "ai / dev tools").industry).to eq("AI / Dev Tools")
      expect(described_class.new(industry: "Astrology").industry).to be_nil
    end
  end
end
