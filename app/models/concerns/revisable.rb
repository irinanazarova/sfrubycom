module Revisable
  extend ActiveSupport::Concern

  UNREVISED_ATTRIBUTES = %w[created_at updated_at].freeze

  included do
    has_many :revisions, as: :record
  end

  def save_with_revision(api_token: nil, user: nil)
    transaction do
      next false unless save

      changeset = saved_changes.except(*UNREVISED_ATTRIBUTES)
      revisions.create!(api_token:, user:, author_name: (api_token || user).name, action: previously_new_record? ? "create" : "update", changeset:) if changeset.any?
      true
    end
  end
end
