class My::IntroductionOutcomesController < My::BaseController
  before_action :set_introduction

  def edit
  end

  def update
    if @introduction.report_outcome(params.expect(introduction: [:reported_outcome])[:reported_outcome])
      redirect_to my_introductions_path, status: :see_other, notice: t(".thanks")
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def set_introduction
    @introduction = current_user.introductions.passed_on.find(params[:introduction_id])
  end
end
