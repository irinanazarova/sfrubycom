class PostPolicy < ApplicationPolicy
  authorize :user, allow_nil: true

  relation_scope { |posts| user&.admin? ? posts : posts.published }
end
