class ProfilesController < ApplicationController
  def show
    profiles = User::Profile.published.or(User::Profile.where(user: current_user))
    @profile = profiles.find_by!(handle: params[:handle])
  end
end
