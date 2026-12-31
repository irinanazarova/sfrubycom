class ProposalsController < ApplicationController
  include GuestCached
  include ProposalEdited

  MAX_PER_HOUR = 20

  before_action :set_draft

  rate_limit to: MAX_PER_HOUR, within: 1.hour, only: :create, by: -> { current_user&.id || request.remote_ip }, with: -> { refuse_for_now }

  def new
    if params[:draft] && !@draft
      return redirect_to my_proposals_path, notice: t(".draft_gone") if current_user

      flash.now[:notice] = t(".draft_gone")
    end

    @proposal = @draft&.proposal || Proposal.new(speaker_name: current_user&.name, duration_minutes: Proposal::DURATIONS_MINUTES.first)
    set_open_meetups
  end

  def create
    current_user ? submit : keep_draft
  end

  private

  def set_draft
    @draft = Proposal::Draft.find_by_link(params[:draft])
  end

  def submit
    @proposal = current_user.proposals.new(proposal_params)
    sent_already = current_user.proposals.standing.find_by(title: @proposal.title, description: @proposal.description)
    @proposal = sent_already if sent_already
    return refuse unless sent_already ? sent_already.revise(proposal_params) : @proposal.save

    @draft&.destroy
    redirect_to my_proposal_path(@proposal), status: :see_other, notice: sent_already ? t(".sent_already") : t(".sent")
  end

  def keep_draft
    draft = Proposal::Draft.new(content: proposal_params.to_h)
    @proposal = draft.proposal
    return refuse unless draft.save

    return_after_auth_to(new_proposal_path(draft: draft.link_token))
    redirect_to auth_sign_in_path, status: :see_other, notice: t(".kept")
  end

  def refuse(status: :unprocessable_content)
    set_open_meetups
    render :new, status:
  end

  def refuse_for_now
    @proposal = Proposal.new(proposal_params)
    flash.now[:alert] = t("proposals.create.too_many")
    refuse(status: :too_many_requests)
  end
end
