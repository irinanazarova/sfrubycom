require "rails_helper"

describe "/api/schedule_blocks" do
  let(:headers) { {"Authorization" => "Bearer #{create(:api_token).plain_token}"} }

  describe "PATCH /:id" do
    let_it_be(:schedule_block) { create(:schedule_block) }

    let(:form_params) { {} }
    let(:params) { {attributes: form_params} }
    let(:request) { patch "/api/schedule_blocks/#{schedule_block.id}", params:, headers:, as: :json }

    specify "with a start and an end" do
      form_params.merge!(starts_at: "2031-02-28T10:00:00-08:00", ends_at: "2031-02-28 11:00")

      is_expected.to have_http_status(:ok)
      expect(schedule_block.reload.starts_at).to eq(Time.utc(2031, 2, 28, 18))
    end

    ["Monday", "10:30", "2031-02-31 10:00"].each do |loose_time|
      specify "with the start #{loose_time}" do
        form_params[:starts_at] = loose_time

        expect { request }.not_to change { schedule_block.reload.starts_at }
        is_expected.to have_http_status(:unprocessable_content)
      end
    end
  end
end
