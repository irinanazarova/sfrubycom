FactoryBot.define do
  factory :job_mark do
    user
    job
    kind { "saved" }
  end
end
