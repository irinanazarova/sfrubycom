require "rails_helper"

describe Github::Authorization do
  subject(:authorization) { described_class.new(client_id: "id", client_secret: "hidden") }

  let(:redirect_uri) { "https://sfruby.com/stars/callback" }

  describe "#url" do
    it "carries the state and the return address" do
      query = Rack::Utils.parse_query(URI(authorization.url(state: "abc", redirect_uri:)).query)

      expect(query).to eq("client_id" => "id", "state" => "abc", "redirect_uri" => redirect_uri)
    end
  end

  describe "#token_for" do
    let(:http) { instance_double(Net::HTTP) }
    let(:response) { Net::HTTPOK.new("1.1", "200", "OK") }

    before do
      allow(Net::HTTP).to receive(:start).with("github.com", hash_including(read_timeout: 5)).and_yield(http)
      allow(http).to receive(:request).and_return(response)
    end

    it "exchanges the code for the reader's token" do
      allow(response).to receive(:body).and_return({access_token: "reader-token"}.to_json)

      expect(authorization.token_for(code: "abc", redirect_uri:)).to eq("reader-token")
      expect(http).to have_received(:request) do |request|
        expect(Rack::Utils.parse_query(request.body)).to eq("client_id" => "id", "client_secret" => "hidden", "code" => "abc", "redirect_uri" => redirect_uri)
      end
    end

    it "fails when GitHub refuses the code" do
      allow(response).to receive(:body).and_return({error: "bad_verification_code"}.to_json)

      expect { authorization.token_for(code: "old", redirect_uri:) }.to raise_error(described_class::Error, /bad_verification_code/)
    end
  end
end
