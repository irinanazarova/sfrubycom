require "rails_helper"

describe "/api/events" do
  let(:headers) { {"Authorization" => "Bearer #{create(:api_token).plain_token}"} }

  let_it_be(:event) { create(:event, kind: "meetup") }

  describe "PATCH /:id" do
    let(:form_params) { {kind: "workshop"} }
    let(:params) { {attributes: form_params} }
    let(:request) { patch "/api/events/#{event.id}", params:, headers:, as: :json }

    specify do
      expect { request }.to change { event.reload.kind }.to("workshop")
    end

    specify "a column that Luma owns" do
      form_params[:name] = "Renamed"

      expect { request }.not_to change { event.reload.name }
      is_expected.to have_http_status(:unprocessable_content)
    end
  end
end
