require "rails_helper"

describe JobsHelper do
  describe "#job_filters_in_words" do
    it "names each filter as the board does" do
      create(:company, industry: "AI / Dev Tools")

      expect(helper.job_filters_in_words("industry" => "ai-dev-tools", "salary" => "150", "worktype" => "hybrid,remote", "q" => "c++, rails"))
        .to eq("AI / Dev Tools, $150k+, Hybrid, Remote, “c++, rails”")
    end

    it "names a company as the company writes its name" do
      create(:company, name: "TRMNL", slug: "trmnl")

      expect(helper.job_filters_in_words("company" => "trmnl")).to eq("TRMNL")
    end

    it "has words for no filters" do
      expect(helper.job_filters_in_words({})).to eq("All jobs")
    end
  end
end
