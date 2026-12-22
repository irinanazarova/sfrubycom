module Job::Reviewable
  extend ActiveSupport::Concern

  UNSET_VALUES = [nil, "", []].freeze

  included do
    enum :suggested_decision, Job::Suggestion::DECISIONS.index_with(&:itself), prefix: :suggested, validate: {allow_nil: true}

    validates :suggested_reason, presence: true, if: :suggested_decision?

    scope :proposed_by_scan, -> { where.not(board_posting_id: nil) }
    scope :awaiting_review, -> { pending_review.proposed_by_scan.where(suggested_decision: nil) }
    scope :least_recently_attempted_first, -> { order(arel_table[:review_attempted_at].asc.nulls_first, :id) }
    scope :review_attempted_since, ->(time) { where(review_attempted_at: time..) }
  end

  def awaiting_review? = pending_review? && board_posting_id.present? && suggested_decision.nil?

  def fetch_board_postings
    location = JobBoard.locate(url)
    JobBoards.reader(location.kind).postings(location.org) if location
  end

  def suggest!(suggestion, posting: nil)
    with_lock do
      next unless awaiting_review?

      drafted = suggestion.listing.select { |field, _| blank_or_as_posted?(field, posting) }
      update!(suggested_decision: suggestion.decision, suggested_reason: suggestion.reason, **drafted)
      company.fill_in!(industry: suggestion.industry)
    end
  end

  def suggested_hold_reason = (suggested_reason if suggested_hold?)

  def suggested_archive_reason = (suggested_reason if suggested_archive?)

  private

  def blank_or_as_posted?(field, posting)
    posted = {"location" => posting&.location, "salary" => posting&.pay}
    UNSET_VALUES.include?(self[field]) || (posted.key?(field) && self[field] == posted[field])
  end
end
