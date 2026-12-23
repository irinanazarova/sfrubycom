class ProfilesController < ApplicationController
  def show
    @profile = authorized_scope(User::Profile.all).find_by!(handle: params[:handle])
  end
end
