class Recruiting::CandidatesController < Recruiting::BaseController
  before_action :set_candidate, only: %i[show update]

  def index
    @company = current_recruiter.company
    @candidates_by_stage = authorized_scope(Introduction.newest_first).includes(user: :profile).group_by(&:stage)
  end

  def show
    current_user.product_events.candidate_views.create!(subject: @candidate) if counts_activity?
  end

  def update
    if @candidate.review(by: current_user, **params.expect(candidate: %i[stage company_note note_version]).to_h.symbolize_keys)
      redirect_to recruiting_candidate_path(@candidate), status: :see_other, notice: t(".saved")
    else
      render :show, status: :unprocessable_content
    end
  end

  private

  def set_candidate
    @candidate = authorized_scope(Introduction.all).find(params[:id])
  end
end
