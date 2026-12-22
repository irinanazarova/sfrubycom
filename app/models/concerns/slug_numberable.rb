module SlugNumberable
  extend ActiveSupport::Concern

  class_methods do
    def unused_slug(base)
      numbered = (2..).lazy.map { "#{base}-#{it}" }
      [base].chain(numbered).find { !exists?(slug: it) }
    end
  end
end
