require "rails_helper"

describe "/api/schema" do
  let(:headers) { {"Authorization" => "Bearer #{create(:api_token).plain_token}"} }

  describe "GET /" do
    let(:request) { get "/api/schema", headers: }

    specify do
      is_expected.to have_http_status(:ok)

      events = response.parsed_body.find { it["resource"] == "events" }
      expect(events["actions"]).to contain_exactly("index", "show", "update", "revisions")
      expect(events["attributes"]).to include(
        {"name" => "kind", "type" => "string", "writable" => true, "required" => true, "values" => Event.kinds.keys},
        {"name" => "name", "type" => "string", "writable" => false, "required" => false}
      )
      expect(response.parsed_body.pluck("resource")).to include("companies", "talks", "conferences", "ticket_tiers")
    end
  end
end
