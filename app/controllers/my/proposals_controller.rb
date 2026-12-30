class My::ProposalsController < My::BaseController
  include ProposalEdited

  before_action :set_proposal, except: :index

  def index
    @proposals = current_user.proposals.newest_first
  end

  def show
  end

  def edit
    return redirect_to my_proposal_path(@proposal) if @proposal.withdrawn?

    set_open_meetups
  end

  def update
    if @proposal.revise(proposal_params)
      redirect_to my_proposal_path(@proposal), status: :see_other, notice: t(".saved")
    elsif @proposal.withdrawn?
      redirect_to my_proposal_path(@proposal), status: :see_other
    else
      set_open_meetups
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    withdrawn = @proposal.withdraw
    redirect_to my_proposal_path(@proposal), status: :see_other, notice: (t(".withdrawn") if withdrawn)
  end

  private

  def set_proposal
    @proposal = current_user.proposals.find(params[:id])
  end
end
