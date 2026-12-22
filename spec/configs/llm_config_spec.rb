require "rails_helper"

describe LLMConfig do
  it "gives RubyLLM the key" do
    expect(RubyLLM.config.anthropic_api_key).to eq(described_class.anthropic_api_key)
  end
end
