module Avo::FoundBySlug
  extend ActiveSupport::Concern

  included do
    self.find_record_method = -> { id.is_a?(Array) ? query.where(slug: id) : query.find_by(slug: id) || query.find(id) }
  end
end
