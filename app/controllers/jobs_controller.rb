class JobsController < ApplicationController
  def index
    jobs = Job.listed.newest_first.includes(company: {logo_attachment: {blob: {variant_records: {image_attachment: :blob}}}})
    @board = Job::Board.new(jobs, filters: params.permit(*Job::Board::PARAMS).to_h)
  end
end
