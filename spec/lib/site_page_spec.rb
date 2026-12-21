require "rails_helper"

describe SitePage do
  describe ".all" do
    it "lists pages that a controller serves, each once" do
      paths = described_class.all.map(&:path)

      expect(paths).to all(satisfy { Rails.application.routes.recognize_path(it) })
      expect(paths).to eq(paths.uniq)
    end
  end
end
