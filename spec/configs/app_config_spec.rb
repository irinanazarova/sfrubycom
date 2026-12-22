require "rails_helper"

describe AppConfig do
  describe "#trusted_proxies" do
    let(:visitor_ip) do
      app = ->(env) { [200, {}, [ActionDispatch::Request.new(env).remote_ip]] }
      middleware = ActionDispatch::RemoteIp.new(app, true, described_class.trusted_proxies)
      env = Rack::MockRequest.env_for("/", "REMOTE_ADDR" => "127.0.0.1", "HTTP_X_FORWARDED_FOR" => "9.9.9.9, 203.0.113.7, 66.241.124.151")
      middleware.call(env).last.first
    end

    it "finds the visitor behind the proxies of the platform, and ignores an address that the visitor made up" do
      described_class.with(proxy_ips: ["66.241.124.151", "2a09:8280:1::246:3774:0"]) do
        expect(visitor_ip).to eq("203.0.113.7")
      end
    end

    it "takes a proxy that it does not know for the visitor" do
      expect(visitor_ip).to eq("66.241.124.151")
    end
  end
end
