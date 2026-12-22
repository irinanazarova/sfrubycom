RubyLLM.configure do |config|
  config.anthropic_api_key = LLMConfig.anthropic_api_key
  config.logger = Rails.logger
end

RubyLLM::Prompt.roots << Rails.root.join("app/agents")
