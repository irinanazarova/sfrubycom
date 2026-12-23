require "rails_helper"

describe "/api/people" do
  let(:headers) { {"Authorization" => "Bearer #{create(:api_token).plain_token}"} }
  let!(:person) { create(:person, user: create(:user)) }

  before { create(:person) }

  describe "GET /" do
    it "neither shows the account of a person nor searches by it" do
      get "/api/people", params: {user_id: person.user_id}, headers: headers

      expect(response.parsed_body.size).to eq(2)
      expect(response.parsed_body.flat_map(&:keys)).not_to include("user_id")
    end
  end
end
