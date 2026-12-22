module Sluggable
  extend ActiveSupport::Concern

  SLUG_FORMAT = /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/

  included do
    normalizes :slug, with: -> { it.strip.downcase.tr("_", "-") }

    validates :slug, presence: true, uniqueness: true, format: {with: SLUG_FORMAT}
  end

  def to_param = slug
end
