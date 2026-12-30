class BotRun < ApplicationRecord
  BOTS = %w[job_board_scan job_review new_jobs_slack job_alerts].freeze
  STATUSES = %w[running succeeded failed].freeze
  RETENTION = 90.days
  MAX_ERROR_LENGTH = 1_000

  enum :status, STATUSES.index_with(&:itself), default: "running", validate: true

  validates :bot, inclusion: {in: BOTS}

  scope :expired, -> { where(created_at: ...RETENTION.ago) }

  def succeed!(comment:) = update!(status: "succeeded", comment:, finished_at: Time.current)

  def fail!(error, comment:)
    update!(status: "failed", comment:, error: "#{error.class}: #{error.message}".truncate(MAX_ERROR_LENGTH), finished_at: Time.current)
  end
end
