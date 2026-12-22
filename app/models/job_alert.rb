class JobAlert < ApplicationRecord
  MAX_PER_USER = 10

  belongs_to :user

  generates_token_for :unsubscribe

  normalizes :board_query, with: -> { Job::Board.normalize_query(it) }

  before_validation(on: :create) { self.covered_until ||= Time.current }

  validates :board_query, uniqueness: {scope: :user_id}, length: {maximum: 500}
  validate :user_below_limit, on: :create

  def filters = Rack::Utils.parse_query(board_query)

  def take_new_jobs
    with_lock do
      now = Time.current
      candidates = Job.listed.turned_live_between(covered_until, now).newest_first.includes(:company)
      update!(covered_until: now)
      Job::Board.new(candidates, filters:).results
    end
  end

  private

  def user_below_limit
    errors.add(:base, :too_many, count: MAX_PER_USER) if user && user.job_alerts.where.not(id:).count >= MAX_PER_USER
  end
end
