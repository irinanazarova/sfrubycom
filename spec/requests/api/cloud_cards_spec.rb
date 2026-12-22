require "rails_helper"

describe "/api/cloud_cards" do
  let(:api_token) { create(:api_token) }
  let(:headers) { {"Authorization" => "Bearer #{api_token.plain_token}"} }

  let_it_be(:team) { create(:conference_team) }

  describe "POST /" do
    let(:form_params) { {team_id: team.id, person_name: "Ada Lovelace", url: "https://clouds.sfruby.com/e/2026-bits/ada-lovelace"} }
    let(:params) { {attributes: form_params} }
    let(:request) { post "/api/cloud_cards", params:, headers:, as: :json }

    specify do
      expect { request }.to change { team.reload.cloud_cards_count }.by(1).and change(api_token.revisions, :count).by(1)
      is_expected.to have_http_status(:created)
    end

    specify "with a link that is not https" do
      form_params[:url] = "http://clouds.sfruby.com/e/2026-bits/ada-lovelace"

      expect { request }.not_to change(CloudCard, :count)
      is_expected.to have_http_status(:unprocessable_content)
    end
  end
end
