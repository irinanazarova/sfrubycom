class My::ApplyClicksController < My::BaseController
  rate_limit to: 100, within: 1.hour, by: -> { current_user&.id }

  def create
    job = Job.ever_live.find_by!(slug: params[:job_slug])
    current_user.product_events.apply_clicks.create!(subject: job)
    head :no_content
  end
end
