FactoryBot.define do
  factory :job_board do
    kind { "greenhouse" }
    sequence(:org) { "board#{it}" }
  end
end
