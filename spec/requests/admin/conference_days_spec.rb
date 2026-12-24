require "rails_helper"

describe "/admin/resources/conference_days", :signed_in do
  let(:user) { create(:user, :admin) }
  let(:links) { [{"label" => "Send an email", "url" => "mailto:hi@sfruby.com"}] }
  let(:day) { create(:conference_day, links:) }

  describe "GET /:id/edit" do
    let(:request) { get "/admin/resources/conference_days/#{day.id}/edit" }

    it "shows the links in the format that a save reads" do
      request

      expect(JSON.parse(Nokogiri::HTML(response.body).at("textarea[name='conference/day[links]']").text)).to eq(links)
    end
  end

  describe "PATCH /:id" do
    let(:form_params) { {theme: "Agents", links: JSON.pretty_generate(links)} }
    let(:request) { patch "/admin/resources/conference_days/#{day.id}", params: {"conference/day": form_params} }

    it "keeps the links a list" do
      expect { request }.to change { day.reload.theme }.to("Agents")
      expect(day.links).to eq(links)
    end

    it "takes an empty field as no links" do
      form_params[:links] = ""

      expect { request }.to change { day.reload.links }.to([])
    end

    it "refuses text that is not a list" do
      form_params[:links] = "[{label: Send"

      expect { request }.not_to change { day.reload.attributes }
      is_expected.to have_http_status(:unprocessable_content)
      expect(response.body).to include("[{label: Send")
    end
  end
end
