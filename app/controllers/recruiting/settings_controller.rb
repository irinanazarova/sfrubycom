class Recruiting::SettingsController < Recruiting::BaseController
  before_action :set_recruiter

  def show
  end

  def update
    if @recruiter.update(params.expect(recruiter: [:summary_frequency]))
      redirect_to recruiting_settings_path, status: :see_other, notice: t(".saved")
    else
      render :show, status: :unprocessable_content
    end
  end

  private

  def set_recruiter
    @recruiter = current_recruiter
    authorize! @recruiter
  end
end
