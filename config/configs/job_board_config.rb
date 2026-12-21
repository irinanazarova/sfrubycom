class JobBoardConfig < ApplicationConfig
  attr_config scan: false

  coerce_types scan: :boolean
end
