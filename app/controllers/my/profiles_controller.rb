class My::ProfilesController < My::BaseController
  before_action :set_profile

  def show
  end

  def update
    if current_user.update(profile_params)
      redirect_to my_profile_path, status: :see_other, notice: t(".saved")
    else
      render :show, status: :unprocessable_content
    end
  end

  private

  def set_profile
    @profile = current_user.profile || current_user.build_profile
  end

  def profile_params
    params.expect(user: [:name, profile_attributes: %i[headline location bio website_url linkedin_url published shows_attendance]])
  end
end
