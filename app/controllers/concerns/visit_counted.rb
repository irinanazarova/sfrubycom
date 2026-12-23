module VisitCounted
  extend ActiveSupport::Concern

  PURPOSE_HEADERS = %w[Sec-Purpose X-Sec-Purpose].freeze

  included do
    after_action :record_visit, if: -> { current_user && request.get? && counts_activity? }
  end

  private

  def record_visit = Rails.error.handle(ActiveRecord::ActiveRecordError) { ProductEvent.record_visit(current_user) }

  def counts_activity? = !prefetch? && !impersonation

  def prefetch? = PURPOSE_HEADERS.any? { request.headers[it].to_s.include?("prefetch") }
end
