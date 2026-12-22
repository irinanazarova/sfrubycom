require "rails_helper"

describe GithubUrl do
  describe ".repository_name" do
    {
      "https://github.com/crmne/ruby_llm" => "crmne/ruby_llm",
      "https://github.com/crmne/ruby_llm/" => "crmne/ruby_llm",
      "https://github.com/crmne/ruby_llm.git" => "crmne/ruby_llm",
      "https://github.com/crmne/ruby_llm/issues/1" => nil,
      "https://github.com/crmne" => nil,
      "https://github.com/sponsors/crmne" => nil,
      "https://example.com/crmne/ruby_llm" => nil,
      "/jobs" => nil
    }.each do |url, name|
      specify "#{url} is #{name.inspect}" do
        expect(described_class.repository_name(url)).to eq(name)
      end
    end
  end
end
