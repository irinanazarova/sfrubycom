class JobsController < ApplicationController
  include VisitCounted
  include GuestCached

  def index
    jobs = Job.listed.newest_first.includes(company: {logo_attachment: {blob: {variant_records: {image_attachment: :blob}}}})
    @board = Job::Board.new(jobs, filters: params.permit(*Job::Board::PARAMS).to_h)
    return unless current_user&.engineer?

    @marks_by_job_id = current_user.job_marks.group_by(&:job_id)
    @introductions_by_job_id = current_user.introductions.open.index_by(&:job_id)
    @alert = current_user.job_alerts.find_by(board_query: @board.query_string)
  end
end
