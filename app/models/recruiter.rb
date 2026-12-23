class Recruiter < ApplicationRecord
  SUMMARY_FREQUENCIES = %w[daily weekly off].freeze

  belongs_to :user
  belongs_to :company

  attribute :covered_until, default: -> { Time.current }

  enum :summary_frequency, SUMMARY_FREQUENCIES.index_with(&:itself), prefix: :summary, validate: true

  generates_token_for :unsubscribe

  validates :user, uniqueness: true

  delegate :candidates, to: :company

  def self.admit!(user:, company:)
    find_or_initialize_by(user:).tap do |recruiter|
      recruiter.covered_until = Time.current if recruiter.company != company
      recruiter.update!(company:, removed_at: nil)
    end
  end

  def active? = removed_at.nil? && work_address.present?

  def work_address = user.confirmed_addresses.find { company.owns_address?(it) }

  def remove(at: Time.current) = removed_at? || update(removed_at: at)

  def summary_due?(date) = summary_daily? || (summary_weekly? && date.monday?)

  def take_new_candidates(at: Time.current)
    with_lock do
      next [] unless active?

      new_candidates = candidates.passed_on_between(covered_until, at).newest_first.includes(user: :profile).to_a
      update!(covered_until: at)
      new_candidates
    end
  end
end
