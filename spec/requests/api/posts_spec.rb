require "rails_helper"

describe "/api/posts" do
  let(:api_token) { create(:api_token) }
  let(:headers) { {"Authorization" => "Bearer #{api_token.plain_token}"} }

  let_it_be(:author) { create(:person) }

  describe "POST /" do
    let(:form_params) { {title: "January at Datadog", body: "Hello!", author_id: author.id} }
    let(:params) { {attributes: form_params} }
    let(:request) { post "/api/posts", params:, headers:, as: :json }

    it "creates a draft" do
      expect { request }.to change(Post, :count).by(1).and change(api_token.revisions, :count).by(1)
      is_expected.to have_http_status(:created)
      expect(Post.last).not_to be_published
    end

    it "cannot publish" do
      form_params[:published_at] = "2026-12-01"

      expect { request }.not_to change(Post, :count)
      is_expected.to have_http_status(:unprocessable_content)
    end
  end
end
