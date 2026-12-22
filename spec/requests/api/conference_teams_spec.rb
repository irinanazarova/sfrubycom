require "rails_helper"

describe "/api/conference_teams" do
  let(:api_token) { create(:api_token) }
  let(:headers) { {"Authorization" => "Bearer #{api_token.plain_token}"} }

  let_it_be(:team) { create(:conference_team, attendees_count: 3) }

  describe "PATCH /:id" do
    let(:form_params) { {attendees_count: 5} }
    let(:params) { {attributes: form_params} }
    let(:request) { patch "/api/conference_teams/#{team.id}", params:, headers:, as: :json }

    specify do
      expect { request }.to change { team.reload.attendees_count }.to(5).and change(api_token.revisions, :count).by(1)
    end

    specify "with one person" do
      form_params[:attendees_count] = 1

      expect { request }.not_to change { team.reload.attendees_count }
      is_expected.to have_http_status(:unprocessable_content)
    end
  end
end
