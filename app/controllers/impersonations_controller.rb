class ImpersonationsController < AdminController
  def create
    user = User.find(params.expect(:user_id))
    authorize! user, to: :impersonate?

    impersonation&.stop
    session[:impersonation_id] = user.impersonations.create!(organizer: current_user).id
    redirect_to user.recruiter ? recruiting_candidates_path : my_profile_path, status: :see_other
  end

  def destroy
    impersonation&.stop
    session.delete(:impersonation_id)
    redirect_to avo.resources_users_path, status: :see_other
  end
end
