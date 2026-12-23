class Recruiting::BasePolicy < ApplicationPolicy
  private

  def company = @company ||= (user.recruiter.company if user.recruiter&.active?)
end
