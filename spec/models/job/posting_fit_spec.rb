require "rails_helper"

describe Job::PostingFit do
  describe ".fits?" do
    let(:posting) { JobBoards::Posting.new(id: "1", title: "Senior Software Engineer", url: "https://jobs.example.com/1", location: "San Francisco, CA", text: "Our Rails monolith") }

    it "takes an engineering role in California at a Rails company" do
      expect(described_class.fits?(posting)).to be(true)
      expect(described_class.fits?(posting.with(title: "Ruby Engineer", text: ""))).to be(true)
    end

    it "skips a role outside the board's scope" do
      expect(described_class.fits?(posting.with(title: "Product Manager, Rails Platform"))).to be(false)
      expect(described_class.fits?(posting.with(location: "London, UK"))).to be(false)
      expect(described_class.fits?(posting.with(text: "Go and payment rails"))).to be(false)
    end
  end

  describe ".engineering_title?" do
    it "keeps the engineering managers of a Rails team and skips the other managers" do
      expect(described_class.engineering_title?("Software Engineering Manager")).to be(true)
      expect(described_class.engineering_title?("Engineering Manager, Payments")).to be(true)
      expect(described_class.engineering_title?("Security Engineer")).to be(false)
      expect(described_class.engineering_title?("Program Manager")).to be(false)
    end
  end

  describe ".in_scope_location?" do
    it "takes California anywhere, and remote in the US or with no other country" do
      expect(described_class.in_scope_location?("New York, NY; Oakland, CA")).to be(true)
      expect(described_class.in_scope_location?("Remote - US")).to be(true)
      expect(described_class.in_scope_location?("Remote")).to be(true)
      expect(described_class.in_scope_location?("Remote, Canada")).to be(false)
      expect(described_class.in_scope_location?("New York, NY")).to be(false)
    end
  end

  describe ".rails_codebase?" do
    it "takes Rails, or Ruby named more than once, and skips payment rails" do
      expect(described_class.rails_codebase?("Ruby on Rails and React")).to be(true)
      expect(described_class.rails_codebase?("We write Ruby. Ruby services run our API.")).to be(true)
      expect(described_class.rails_codebase?("Python, Go or Ruby")).to be(false)
      expect(described_class.rails_codebase?("Stablecoin rails and payments rails for banks")).to be(false)
    end
  end
end
