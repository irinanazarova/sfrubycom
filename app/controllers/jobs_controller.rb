class JobsController < ApplicationController
  def index
    jobs = Job.live.newest_first.includes(company: {logo_attachment: {blob: {variant_records: {image_attachment: :blob}}}})
    @board = Job::Board.new(jobs, filters: params.permit(*Job::Board::PARAMS).to_h)
  end
end
