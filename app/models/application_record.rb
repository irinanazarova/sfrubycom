class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  WEB_URL = %r{\Ahttps?://\S+\z}
  HTTPS_URL = %r{\Ahttps://\S+\z}
end
