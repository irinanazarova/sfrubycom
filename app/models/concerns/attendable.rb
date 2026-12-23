module Attendable
  extend ActiveSupport::Concern

  LATE_CHECK_INS_PERIOD = 7.days
  CHECK_INS_RETRY_INTERVAL = 1.day

  included do
    has_many :check_ins, as: :gathering, dependent: :delete_all
    has_many :hostings, as: :gathering, dependent: :delete_all

    scope :check_ins_due, ->(now = Time.current) do
      over(now).where.not(luma_id: nil)
        .and(where(check_ins_attempted_at: nil).or(where(check_ins_attempted_at: ..now - CHECK_INS_RETRY_INTERVAL)))
        .and(where(check_ins_imported_at: nil).or(ended_since(now - LATE_CHECK_INS_PERIOD)))
    end
  end

  def replace_attendance!(checked_in_at_by_digest:, host_digests:, at:)
    transaction do
      update_columns(check_ins_attempted_at: at, check_ins_imported_at: at)
      replace_unless_empty!(check_ins, checked_in_at_by_digest.map { |email_digest, checked_in_at| {email_digest:, checked_in_at:} })
      replace_unless_empty!(hostings, host_digests.map { {email_digest: it} })
    end
  end

  def record_failed_check_ins_import!(at: Time.current) = update_columns(check_ins_attempted_at: at)

  private

  def replace_unless_empty!(records, attributes_of_new_records)
    return if attributes_of_new_records.empty?

    records.delete_all
    records.create!(attributes_of_new_records)
  end
end
