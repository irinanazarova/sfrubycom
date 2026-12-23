class My::BaseController < ApplicationController
  include VisitCounted

  before_action :authenticate!

  private

  def account_home_path = current_user.recruiter ? recruiting_candidates_path : my_jobs_path
end
