module AudienceRecordable
  extend ActiveSupport::Concern

  included do
    belongs_to :user, optional: true

    enum :audience, User::AUDIENCES.index_with(&:itself), validate: true

    before_validation(on: :create) { self.audience = user.audience if user }
  end
end
