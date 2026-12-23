require "rails_helper"

describe "/jobs.md" do
  describe "GET /" do
    let(:request) { get "/jobs.md" }

    let_it_be(:job) { create(:job, company: create(:company, name: "Ruby & Rails Co")) }

    it "is the Markdown twin of the page, with its text as written" do
      is_expected.to have_http_status(:ok)
      expect(response.media_type).to eq("text/markdown")
      expect(response.body).to include("at Ruby & Rails Co")
      expect(response.headers["link"]).to eq(%(<http://localhost:3000/jobs>; rel="canonical", <http://localhost:3000/jobs>; rel="alternate"; type="text/html"))
    end
  end
end

describe "/jobs" do
  describe "GET /" do
    let(:headers) { {"Accept" => "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8"} }
    let(:request) { get "/jobs", headers: }

    it "links its Markdown twin" do
      is_expected.to have_http_status(:ok)
      expect(response.media_type).to eq("text/html")
      expect(response.headers["link"]).to end_with(%(<http://localhost:3000/jobs.md>; rel="alternate"; type="text/markdown"))
      expect(response.headers["vary"]).to include("Accept")
    end

    {
      "text/markdown" => ["text/markdown", "for a client that asks for Markdown"],
      "text/markdown, text/html, */*" => ["text/markdown", "for a client that prefers Markdown"],
      "text/html, text/markdown" => ["text/markdown", "for a tie, as coding agents send it"],
      "text/html, text/markdown;q=0.5" => ["text/html", "for a client that prefers HTML"],
      "text/markdown;q=0, text/html" => ["text/html", "for a client that refuses Markdown"],
      "*/*" => ["text/html", "for a browser's */*"]
    }.each do |accepted, (media_type, rule)|
      specify "is #{media_type} #{rule} (Accept: #{accepted})" do
        headers["Accept"] = accepted

        is_expected.to have_http_status(:ok)
        expect(response.media_type).to eq(media_type)
      end
    end

    specify "Accept: image/png" do
      headers["Accept"] = "image/png"

      is_expected.to have_http_status(:not_acceptable)
    end
  end
end

describe "/sponsors-2025" do
  describe "GET /" do
    let(:request) { get "/sponsors-2025", headers: {"Accept" => "text/markdown"} }

    let_it_be(:conference) { create(:conference, year: 2025) }

    it "is HTML for a client that prefers Markdown, since the page has no twin" do
      is_expected.to have_http_status(:ok)
      expect(response.media_type).to eq("text/html")
    end
  end
end

describe "/sponsors-2025.md" do
  describe "GET /" do
    let(:request) { get "/sponsors-2025.md" }

    let_it_be(:conference) { create(:conference, year: 2025) }

    it "is not found, in Markdown" do
      is_expected.to have_http_status(:not_found)
      expect(response.media_type).to eq("text/markdown")
      expect(response.body).to include("http://localhost:3000/llms.txt")
    end
  end
end

describe "/sponsor-2026.md" do
  describe "GET /" do
    let(:request) { get "/sponsor-2026.md" }

    let_it_be(:conference) { create(:conference, year: 2026) }
    let_it_be(:package) { create(:sponsor_package, conference:, name: "Pickaxe") }

    it "lists each closed package once, and gives no reasons to sponsor" do
      is_expected.to have_http_status(:ok)
      expect(response.body.scan("Pickaxe").size).to eq(1)
      expect(response.body).not_to include("Why sponsor")
    end
  end
end

describe "/no-such-page.md" do
  describe "GET /", :error_pages do
    let(:request) { get "/no-such-page.md" }

    it "is not found, in Markdown, though the exceptions app renders it at /404" do
      is_expected.to have_http_status(:not_found)
      expect(response.media_type).to eq("text/markdown")
      expect(response.body).to include("http://localhost:3000/llms.txt")
    end
  end
end

describe "/index.md" do
  describe "GET /" do
    let(:request) { get "/index.md" }

    let_it_be(:conference) { create(:conference, year: 2027, starts_on: 1.year.from_now.to_date) }

    it "is the Markdown twin of the home page" do
      is_expected.to have_http_status(:ok)
      expect(response.media_type).to eq("text/markdown")
      expect(response.headers["link"]).to start_with(%(<http://localhost:3000/>; rel="canonical"))
    end
  end
end

describe "/%2Fevil.example/jobs/index.md" do
  describe "GET /" do
    let(:request) { get "/%2Fevil.example/jobs/index.md" }

    it "stays on this site" do
      is_expected.to redirect_to("/%2Fevil.example/jobs.md")
    end
  end
end

describe "/a%20page/index.md" do
  describe "GET /" do
    let(:request) { get "/a%20page/index.md" }

    it { is_expected.to redirect_to("/a%20page.md") }
  end
end

describe "/jobs/index.md" do
  describe "GET /" do
    let(:params) { {} }
    let(:request) { get "/jobs/index.md", params: }

    it "redirects to the twin, since agents append index.md to a URL that ends in a slash" do
      is_expected.to have_http_status(:moved_permanently).and redirect_to("/jobs.md")
    end

    specify "?level=entry" do
      params[:level] = "entry"

      is_expected.to redirect_to("/jobs.md?level=entry")
    end
  end
end
