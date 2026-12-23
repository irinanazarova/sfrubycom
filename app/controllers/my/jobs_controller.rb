class My::JobsController < My::BaseController
  def index
    @marks_by_kind = current_user.job_marks.newest_first.includes(job: :company).group_by(&:kind)
    @alerts = current_user.job_alerts.order(:created_at)
  end
end
