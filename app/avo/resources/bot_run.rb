class Avo::Resources::BotRun < Avo::BaseResource
  class BotFilter < Avo::Filters::SelectFilter
    self.name = "Bot"

    def apply(_request, query, bot) = query.where(bot:)

    def options = ::BotRun::BOTS.index_with(&:humanize)
  end

  class StatusFilter < Avo::Filters::SelectFilter
    self.name = "Status"

    def apply(_request, query, status) = query.where(status:)

    def options = ::BotRun::STATUSES.index_with(&:humanize)
  end

  MAX_INDEX_TEXT_LENGTH = 120
  SHORT_ON_INDEX = -> { view.index? ? value&.truncate(MAX_INDEX_TEXT_LENGTH) : value }

  self.icon = "tabler/outline/robot"
  self.default_sort_column = :created_at
  self.description = "What the job board bots did, newest first. Runs are kept for #{::BotRun::RETENTION.in_days.to_i} days."

  def fields
    field :created_at, as: :date_time, name: "Started at", readonly: true, link_to_record: true
    field :bot, as: :text, readonly: true, format_using: -> { value&.humanize }
    field :status, as: :badge, options: {success: "succeeded", danger: "failed", info: "running"},
      help: "Running for hours: a restart of the server usually cut the run off"
    field :error, as: :text, readonly: true, format_using: SHORT_ON_INDEX
    field :comment, as: :text, readonly: true, format_using: SHORT_ON_INDEX
    field :finished_at, as: :date_time, readonly: true, hide_on: :index
  end

  def filters
    filter BotFilter
    filter StatusFilter
  end
end
