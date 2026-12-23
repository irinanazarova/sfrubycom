class Recruiting::SettingsController < Recruiting::BaseController
  def show
    @recruiter = current_recruiter
  end

  def update
    @recruiter = current_recruiter

    if @recruiter.update(params.expect(recruiter: [:summary_frequency]))
      redirect_to recruiting_settings_path, status: :see_other, notice: t(".saved")
    else
      render :show, status: :unprocessable_content
    end
  end
end
