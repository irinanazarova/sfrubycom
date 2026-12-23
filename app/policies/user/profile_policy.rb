class User::ProfilePolicy < ApplicationPolicy
  authorize :user, allow_nil: true

  relation_scope { |profiles| profiles.published.or(profiles.where(user:)) }
end
