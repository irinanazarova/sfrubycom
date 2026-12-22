require "ruby_llm/test"

RubyLLM::Models.singleton_class.prepend(RubyLLM::Test::ResolveWithTestProvider)

RSpec.configure do |config|
  config.before { RubyLLM::Test.reset }
end
