class AstroConfig < ApplicationConfig
  attr_config root: "../sfrubycom"

  def root_path = Rails.root.join(root)
end
