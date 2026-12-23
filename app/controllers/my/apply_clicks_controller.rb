class My::ApplyClicksController < My::BaseController
  def create
    job = Job.ever_live.find_by!(slug: params[:job_slug])
    current_user.product_events.create!(name: "apply_click", subject: job)
    head :no_content
  end
end
