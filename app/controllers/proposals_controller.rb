class ProposalsController < ApplicationController
  include GuestCached
  include ProposalEdited

  MAX_PER_HOUR = 20

  rate_limit to: MAX_PER_HOUR, within: 1.hour, only: :create, with: -> { redirect_to new_proposal_path, alert: t("proposals.create.too_many") }

  def new
    @draft = Proposal::Draft.find_by_link(params[:draft])
    @proposal = @draft&.proposal || Proposal.new(speaker_name: current_user&.name, duration_minutes: Proposal::DURATIONS_MINUTES.first)
    set_open_meetups
  end

  def create
    current_user ? submit : keep_draft
  end

  private

  def submit
    @proposal = current_user.proposals.new(proposal_params)
    return refuse unless @proposal.save

    Proposal::Draft.find_by_link(params[:draft])&.destroy
    redirect_to my_proposal_path(@proposal), status: :see_other, notice: t(".sent")
  end

  def keep_draft
    draft = Proposal::Draft.new(content: proposal_params.to_h)
    @proposal = draft.proposal
    return refuse unless draft.save

    return_after_auth_to(new_proposal_path(draft: draft.link_token))
    redirect_to auth_sign_in_path, status: :see_other, notice: t(".kept")
  end

  def refuse
    @draft = Proposal::Draft.find_by_link(params[:draft])
    set_open_meetups
    render :new, status: :unprocessable_content
  end
end
