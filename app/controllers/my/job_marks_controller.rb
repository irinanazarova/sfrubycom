class My::JobMarksController < My::BaseController
  before_action :set_job

  def update
    current_user.job_marks.find_or_create_by!(job: @job, kind: params[:kind])
    show_marks
  end

  def destroy
    current_user.job_marks.where(job: @job, kind: params[:kind]).destroy_all
    show_marks
  end

  private

  def set_job
    @job = Job.ever_live.find_by!(slug: params[:job_slug])
  end

  def show_marks
    return redirect_to(my_jobs_path, status: :see_other) unless turbo_frame_request?

    render partial: "job_marks/marks", locals: {job: @job, marks: current_user.job_marks.where(job: @job)}
  end
end
