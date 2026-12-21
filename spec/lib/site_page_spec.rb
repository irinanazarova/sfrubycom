require "rails_helper"

describe SitePage do
  describe ".all" do
    it "lists pages that a controller serves, each once" do
      paths = described_class.all.map(&:path)

      expect(paths).to all(satisfy { Rails.application.routes.recognize_path(it) })
      expect(paths).to eq(paths.uniq)
    end
  end

  describe ".twinned" do
    it "lists pages that have a Markdown template" do
      described_class.twinned.each do |page|
        route = Rails.application.routes.recognize_path(page.markdown_path)

        expect(ActionController::Base.new.lookup_context.exists?(route[:action], [route[:controller]], formats: [:md])).to be(true), page.path
      end
    end
  end

  describe SitePage::Twin do
    it "is in a section of llms.txt" do
      expect { described_class.new(section: "Blog", title: "Blog", description: "Posts") }.to raise_error(ArgumentError, /unknown section "Blog"/)
    end
  end

  describe ".markdown_path" do
    it { expect(described_class.markdown_path("/")).to eq("/index.md") }
    it { expect(described_class.markdown_path("/jobs")).to eq("/jobs.md") }
  end

  describe ".html_path" do
    it { expect(described_class.html_path("/index.md")).to eq("/") }
    it { expect(described_class.html_path("/jobs.md")).to eq("/jobs") }
    it { expect(described_class.html_path("/jobs")).to eq("/jobs") }
  end
end
