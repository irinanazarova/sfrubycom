FactoryBot.define do
  factory :host_profile do
    company
    summary { "Builds tools for Ruby teams." }
    ruby_connection { "Runs on Rails since 2012." }
    tag { "Built with Rails" }
  end

  factory :open_source_project do
    company
    sequence(:name) { "gem-#{it}" }
    url { "https://github.com/example/#{name}" }
    description { "A gem for Ruby teams" }
  end
end
