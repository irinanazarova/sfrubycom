FactoryBot.define do
  factory :api_token do
    user { association :user, :admin }
    name { "Claude Code" }
  end
end
