module ProposalEdited
  extend ActiveSupport::Concern

  PERMITTED = [:title, :description, :duration_minutes, :speaker_name, :company_name, :links_text, :open_to_later_dates, {event_ids: []}].freeze

  private

  def proposal_params = params.expect(proposal: PERMITTED)

  def set_open_meetups
    @open_meetups = Event.where(id: Event.open_to_proposals.select(:id)).or(Event.where(id: Proposal::OfferedDate.where(proposal_id: @proposal.id).select(:event_id))).soonest_first.includes(:host_company)
  end
end
