require "rails_helper"

describe CompanyStageAgent do
  describe ".research!" do
    let_it_be(:company) { create(:company, name: "Acme", url: "https://acme.example.com") }

    let(:answer) { "I searched the news.**Funding stage:** **series_a** (March 2026)\nGrowth stage: Early\nEvidence: Series A, $10M, March 2026 (news.example.com)" }

    before { RubyLLM::Test.stub_response(answer) }

    it "reads the stage from the last lines of the answer and fills it in for the next review" do
      expect(described_class.research!(company)).to have_attributes(funding_stage: "series_a", growth_stage: "early", evidence: "Series A, $10M, March 2026 (news.example.com)")
      expect(company.reload).to have_attributes(funding_stage: "series_a", growth_stage: "early")
    end

    it "keeps the stage that an organizer set" do
      company.update!(growth_stage: "large")

      described_class.research!(company)

      expect(company.reload).to have_attributes(funding_stage: "series_a", growth_stage: "large")
    end

    it "cuts the evidence, which is text from the web" do
      RubyLLM::Test.reset
      RubyLLM::Test.stub_response("Evidence: #{"a" * 1_000}")

      expect(described_class.research!(company).evidence.length).to eq(described_class::MAX_EVIDENCE_LENGTH)
    end

    context "when no source says" do
      let(:answer) { "Funding stage: unknown\nGrowth stage: unknown\nEvidence: No source" }

      specify do
        expect(described_class.research!(company)).to have_attributes(funding_stage: nil, growth_stage: nil)
        expect(company.reload.funding_stage).to be_nil
      end
    end

    it "searches the web a limited number of times, for the company and its job boards" do
      create(:job_board, company:, kind: "ashby", org: "acme")

      described_class.research!(company)

      request = RubyLLM::Test.last_request
      expect(request.provider_tools).to eq([{name: :web_search, options: {max_uses: described_class::MAX_WEB_SEARCHES}}])
      expect(JSON.parse(request.messages.last.content)).to eq("name" => "Acme", "url" => "https://acme.example.com", "job_boards" => ["https://jobs.ashbyhq.com/acme"])
    end
  end
end
