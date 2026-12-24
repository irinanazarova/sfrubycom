class My::IntroductionsController < My::BaseController
  MAX_REQUESTS_PER_DAY = 10

  rate_limit to: MAX_REQUESTS_PER_DAY, within: 1.day, only: :create, by: -> { current_user&.id }, with: -> { redirect_to my_introductions_path, alert: t("my.introductions.create.too_many", count: MAX_REQUESTS_PER_DAY) }

  before_action :set_job, only: %i[new create]

  def index
    @introductions = current_user.introductions.newest_first.includes(:job, :company)
  end

  def new
    @introduction = current_user.introductions.new(job: @job, contact_email: current_user.email)
  end

  def create
    @introduction = current_user.introductions.new(job: @job, **introduction_params)

    if @introduction.save
      IntroductionMailer.with(introduction: @introduction).requested.deliver_later unless current_user.introduced_before? && @introduction.pass_on_to_cabinet
      redirect_to my_introductions_path, status: :see_other, notice: t(".#{@introduction.status}")
    else
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    withdrawn = current_user.introductions.find(params[:id]).withdraw
    redirect_to my_introductions_path, status: :see_other, notice: (t(".withdrawn") if withdrawn)
  end

  private

  def set_job
    @job = Job.listed.find_by!(slug: params[:job_slug])
  end

  def introduction_params = params.expect(introduction: %i[note contact_email shares_attendance])
end
