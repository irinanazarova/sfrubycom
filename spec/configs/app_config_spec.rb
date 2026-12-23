require "rails_helper"

describe AppConfig do
  it "names the setting when a proxy address is mistyped" do
    expect { described_class.new(proxy_ips: ["66.241.124"]) }.to raise_error(Anyway::Config::ValidationError, /proxy_ips/)
  end

  describe "#registration_open_for?" do
    it "follows the registration setting" do
      emails = %w[ada@evilmartians.com ada@example.com]
      open_for = ->(settings) { described_class.with(**settings) { emails.select { |email| described_class.registration_open_for?(email) } } }

      expect(open_for.call(registration: "open")).to eq(emails)
      expect(open_for.call(registration: "domains", registration_domains: ["evilmartians.com"])).to eq(["ada@evilmartians.com"])
      expect(open_for.call(registration: "closed")).to be_empty
    end
  end

  describe "#trusted_proxies" do
    let(:visitor_ip) do
      app = ->(env) { [200, {}, [ActionDispatch::Request.new(env).remote_ip]] }
      middleware = ActionDispatch::RemoteIp.new(app, true, described_class.trusted_proxies)
      env = Rack::MockRequest.env_for("/", "REMOTE_ADDR" => "127.0.0.1", "HTTP_X_FORWARDED_FOR" => "9.9.9.9, 203.0.113.7, 66.241.124.151")
      middleware.call(env).last.first
    end

    it "is the proxy list of the app" do
      expect(Rails.application.config.action_dispatch.trusted_proxies).to eq(described_class.trusted_proxies)
    end

    it "finds the visitor behind the listed proxies and ignores a forged address" do
      described_class.with(proxy_ips: ["66.241.124.151", "2a09:8280:1::246:3774:0"]) do
        expect(visitor_ip).to eq("203.0.113.7")
      end
    end

    it "returns the proxy address when the proxy is not listed" do
      expect(visitor_ip).to eq("66.241.124.151")
    end
  end
end
