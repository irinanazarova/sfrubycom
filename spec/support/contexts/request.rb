RSpec.shared_context "shared:request" do
  let(:user) { create(:user) }

  let(:request) { raise NotImplementedError, "Please, define `let(:request) { ... }` in your spec" }

  before do
    sign_in(user) if RSpec.current_example.metadata[:signed_in]
  end

  subject do
    request
    response
  end
end

RSpec.configure do |config|
  config.include_context "shared:request", type: :request
end
