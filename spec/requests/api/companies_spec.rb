require "rails_helper"

describe "/api/companies" do
  let(:api_token) { create(:api_token) }
  let(:headers) { {"Authorization" => "Bearer #{api_token.plain_token}"} }

  let_it_be(:gusto) { create(:company, slug: "gusto", name: "Gusto") }

  describe "GET /" do
    let(:params) { {} }
    let(:request) { get "/api/companies", params:, headers: }

    specify do
      is_expected.to have_http_status(:ok)
      expect(api_token.reload.last_used_at).to be_present
    end

    specify "?slug=gusto" do
      params[:slug] = "gusto"

      expect(subject.parsed_body.pluck("id")).to eq([gusto.id])
    end

    specify "without a token" do
      headers.clear

      is_expected.to have_http_status(:unauthorized)
    end

    specify "with a revoked token" do
      api_token.revoke!

      is_expected.to have_http_status(:unauthorized)
    end
  end

  describe "GET /:slug" do
    let(:request) { get "/api/companies/gusto", headers: }

    it { is_expected.to have_http_status(:ok) }

    specify "unknown" do
      gusto.destroy!

      is_expected.to have_http_status(:not_found)
    end
  end

  describe "POST /" do
    let(:form_params) { {name: "Acme", slug: "acme", ruby_product: "true"} }
    let(:params) { {attributes: form_params} }
    let(:request) { post "/api/companies", params:, headers:, as: :json }

    specify do
      expect { request }.to change(Company, :count).by(1).and change(api_token.revisions, :count).by(1)
      is_expected.to have_http_status(:created)
      expect(Company.find_by!(slug: "acme")).to be_ruby_product
    end

    specify "with an attribute that is not writable" do
      form_params[:created_at] = "2020-01-01"

      expect { request }.not_to change(Company, :count)
      is_expected.to have_http_status(:unprocessable_content)
    end

    specify "invalid" do
      form_params[:slug] = "Not A Slug"

      is_expected.to have_http_status(:unprocessable_content)
    end
  end

  describe "PATCH /:slug" do
    let(:form_params) { {industry: "Fintech"} }
    let(:params) { {attributes: form_params} }
    let(:request) { patch "/api/companies/gusto", params:, headers:, as: :json }

    specify do
      expect { request }.to change { gusto.reload.industry }.to("Fintech")
      is_expected.to have_http_status(:ok)
      expect(gusto.revisions.sole).to have_attributes(api_token:, action: "update", changeset: {"industry" => [nil, "Fintech"]})
    end
  end

  describe "GET /:slug/revisions" do
    let(:request) { get "/api/companies/gusto/revisions", headers: }

    before do
      gusto.industry = "Fintech"
      gusto.save_with_revision(api_token:)
    end

    specify do
      is_expected.to have_http_status(:ok)
      expect(response.parsed_body.sole).to include("action" => "update", "api_token_name" => api_token.name)
    end
  end
end
