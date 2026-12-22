class JobBoardConfig < ApplicationConfig
  config_name :job_board

  attr_config scan: false

  coerce_types scan: :boolean
end
