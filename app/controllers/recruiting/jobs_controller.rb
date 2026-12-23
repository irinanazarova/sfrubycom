class Recruiting::JobsController < Recruiting::BaseController
  REMOVED_BY_COMPANY = "Removed by the company"

  rate_limit to: 30, within: 1.hour, only: :create, by: -> { current_user&.id }, with: -> { redirect_to recruiting_jobs_path, alert: t("recruiting.jobs.create.too_many") }

  before_action :set_job, only: %i[edit update destroy]

  def index
    @company = current_recruiter.company
    @jobs = authorized_scope(Job.newest_first)
  end

  def new
    @job = current_recruiter.company.jobs.new(employment_type: Job::EMPLOYMENT_TYPES.first)
    authorize! @job
  end

  def create
    form = Recruiting::AddJobForm.new(recruiter: current_recruiter, listing: listing_params)
    @job = form.job
    authorize! @job

    if form.save
      redirect_to recruiting_jobs_path, status: :see_other, notice: t(".added")
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if Recruiting::EditJobForm.new(recruiter: current_recruiter, job: @job, listing: listing_params).save
      redirect_to recruiting_jobs_path, status: :see_other, notice: t(".saved")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    removed = @job.assign_status("archived", archive_reason: REMOVED_BY_COMPANY, archived_at: Time.current).save_with_revision(user: current_user)
    redirect_to recruiting_jobs_path, status: :see_other, **(removed ? {notice: t(".removed")} : {alert: t(".not_removed")})
  end

  private

  def set_job
    @job = authorized_scope(Job.all).find_by!(slug: params[:slug])
  end

  def listing_params = params.expect(job: Recruiting::JobForm::LISTING_FIELDS).to_h.symbolize_keys.transform_values(&:presence)
end
