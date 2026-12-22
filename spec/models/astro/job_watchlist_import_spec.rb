require "rails_helper"

describe Astro::JobWatchlistImport do
  subject(:import) { described_class.new(astro: AstroData.new(root: Rails.root.join("spec/fixtures/astro"))) }

  describe "#call" do
    it "watches the board of each company with the evidence that it builds with Ruby, and can run again" do
      binti = create(:company, name: "Binti", slug: "binti")

      import.call

      expect(JobBoard.find_by!(kind: "ashby", org: "binti")).to have_attributes(company: binti,
        evidence: "Open Oct 2026: Senior/Staff DevOps Engineer. HQ: San Francisco")
      expect(JobBoard.find_by!(kind: "lever", org: "backerkit").company).to have_attributes(name: "BackerKit")
      expect { import.call }.not_to change(JobBoard, :count)
    end
  end
end
