class UserPolicy < ApplicationPolicy
  def impersonate? = user.admin? && !record.admin?
end
