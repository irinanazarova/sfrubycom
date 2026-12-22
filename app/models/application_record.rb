class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  HTTPS_URL = %r{\Ahttps://\S+\z}
end
