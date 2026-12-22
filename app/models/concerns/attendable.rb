module Attendable
  extend ActiveSupport::Concern

  LATE_CHECK_INS_PERIOD = 7.days
  CHECK_INS_RETRY_INTERVAL = 1.day

  included do
    has_many :check_ins, as: :gathering, dependent: :delete_all

    scope :check_ins_due, ->(now = Time.current) do
      over(now).where.not(luma_id: nil)
        .and(where(check_ins_attempted_at: nil).or(where(check_ins_attempted_at: ..now - CHECK_INS_RETRY_INTERVAL)))
        .and(where(check_ins_imported_at: nil).or(ended_since(now - LATE_CHECK_INS_PERIOD)))
    end
  end

  def replace_check_ins!(checked_in_at_by_digest, at:)
    transaction do
      update_columns(check_ins_attempted_at: at, check_ins_imported_at: at)
      next if checked_in_at_by_digest.empty?

      check_ins.delete_all
      checked_in_at_by_digest.each { |email_digest, checked_in_at| check_ins.create!(email_digest:, checked_in_at:) }
    end
  end

  def record_failed_check_ins_import!(at: Time.current) = update_columns(check_ins_attempted_at: at)
end
