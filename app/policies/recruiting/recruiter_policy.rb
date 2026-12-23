class Recruiting::RecruiterPolicy < ApplicationPolicy
  def manage? = record.active? && record.user == user
end
