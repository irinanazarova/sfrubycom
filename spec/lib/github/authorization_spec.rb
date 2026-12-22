require "rails_helper"

describe Github::Authorization do
  subject(:authorization) { described_class.new(client_id: "id", client_secret: "hidden") }

  let(:redirect_uri) { "https://sfruby.com/stars/callback" }

  describe "#token_for" do
    let(:response) { Net::HTTPOK.new("1.1", "200", "OK") }

    before { allow(Net::HTTP).to receive(:post).and_return(response) }

    it "exchanges the code for the reader's token" do
      allow(response).to receive(:body).and_return({access_token: "reader-token"}.to_json)

      expect(authorization.token_for(code: "abc", redirect_uri:)).to eq("reader-token")
    end

    it "fails when GitHub refuses the code" do
      allow(response).to receive(:body).and_return({error: "bad_verification_code"}.to_json)

      expect { authorization.token_for(code: "old", redirect_uri:) }.to raise_error(described_class::Error, /bad_verification_code/)
    end
  end
end
