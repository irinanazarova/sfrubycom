class My::JobAlertsController < My::BaseController
  def create
    alert = current_user.job_alerts.find_or_initialize_by(board_query: params.permit(*Job::Board::PARAMS).to_query)
    outcome = alert.save ? {notice: t(".created")} : {alert: alert.errors.full_messages.to_sentence}
    redirect_to jobs_path(alert.filters), status: :see_other, **outcome
  end

  def destroy
    current_user.job_alerts.find(params[:id]).destroy!
    redirect_to my_jobs_path, status: :see_other, notice: t(".removed")
  end
end
