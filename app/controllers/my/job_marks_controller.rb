class My::JobMarksController < My::BaseController
  def create
    mark_params = params.expect(job_mark: %i[job_slug kind])
    job = Job.listed.find_by!(slug: mark_params[:job_slug])
    current_user.job_marks.find_or_create_by(job:, kind: mark_params[:kind])
    render_marks(job)
  end

  def destroy
    mark = current_user.job_marks.find(params[:id])
    mark.destroy!
    render_marks(mark.job)
  end

  private

  def render_marks(job)
    render partial: "job_marks/marks", locals: {job:, marks: current_user.job_marks.where(job:)}
  end
end
