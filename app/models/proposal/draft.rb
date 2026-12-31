class Proposal::Draft < ApplicationRecord
  self.table_name = "proposal_drafts"

  RETENTION = 7.days

  scope :expired, ->(now = Time.current) { where(created_at: ..now - RETENTION) }

  validate :proposal_lacks_only_its_user

  def self.find_by_link(token) = find_signed(token.to_s, purpose: :proposal)

  def link_token = signed_id(purpose: :proposal, expires_in: RETENTION)

  def proposal = @proposal ||= Proposal.new(content)

  private

  def proposal_lacks_only_its_user
    proposal.validate
    errors.add(:content, :invalid) if (proposal.errors.attribute_names - [:user]).any?
  end
end
