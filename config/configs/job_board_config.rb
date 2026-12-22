class JobBoardConfig < ApplicationConfig
  config_name :job_board

  attr_config scan: false,
    review: false,
    review_model: "claude-sonnet-5-5",
    review_daily_limit: 15

  coerce_types scan: :boolean, review: :boolean, review_daily_limit: :integer
end
