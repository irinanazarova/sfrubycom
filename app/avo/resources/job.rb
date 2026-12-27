class Avo::Resources::Job < Avo::BaseResource
  include Avo::FoundBySlug

  class StatusFilter < Avo::Filters::SelectFilter
    extend Avo::LinkedFilter

    self.name = "Status"

    def apply(_request, query, status) = query.where(status:)

    def options = ::Job::STATUSES.index_with(&:humanize)
  end

  class SuggestedDecisionFilter < Avo::Filters::SelectFilter
    self.name = "Suggested decision"

    def apply(_request, query, decision) = query.where(suggested_decision: decision)

    def options = ::Job::Suggestion::DECISIONS.index_with(&:humanize)
  end

  class GoneFromBoardFilter < Avo::Filters::BooleanFilter
    self.name = "Board"

    def apply(_request, query, values) = values["gone"] ? query.gone_from_board : query

    def options = {gone: "Posting gone, hidden from /jobs"}
  end

  class StatusChangeAction < Avo::BaseAction
    private

    def report(outcome, unchanged)
      return succeed(outcome) if unchanged.empty?

      reasons = unchanged.map { "#{it.slug} (#{it.errors.full_messages.to_sentence})" }.join("; ")
      error("Not #{outcome.downcase}: #{reasons}")
    end
  end

  class ApproveAction < StatusChangeAction
    self.name = "Approve"
    self.message = "Puts the selected jobs on /jobs and posts the new ones to #jobs in Slack. A job that misses a detail it needs to go live stays where it is, and the message says why."

    def handle(query:, **)
      not_yet_live = query.reject(&:live?)
      not_approved = query.reject(&:approve)
      NewJobsNotifier.deliver_later(not_yet_live - not_approved)
      report "Approved", not_approved
    end
  end

  class HoldAction < StatusChangeAction
    self.name = "Hold"
    self.message = "Keeps a real Ruby role off the board for now."

    def fields
      field :reason, as: :textarea, help: "Why it waits: \"The company asked to post it in January\". Blank: the reason that the review suggested"
    end

    def handle(query:, fields:, **)
      report "Held", query.reject { it.hold(reason: fields[:reason].presence || it.suggested_hold_reason) }
    end
  end

  class ArchiveAction < StatusChangeAction
    self.name = "Archive"
    self.message = "Takes the selected jobs off the board. The scan skips an archived posting."

    def fields
      field :reason, as: :textarea, help: "\"The posting closed\", \"No Ruby in the stack\". Blank: the reason that the review suggested"
      field :replaced_by_id, as: :select, include_blank: true, name: "Replaced by",
        options: -> { ::Job.live.includes(:company).order(:slug).to_h { ["#{it.company&.name}: #{it.title}", it.id] } }
    end

    def handle(query:, fields:, **)
      replaced_by = ::Job.find_by(id: fields[:replaced_by_id])
      report "Archived", query.reject { it.archive(reason: fields[:reason].presence || it.suggested_archive_reason, replaced_by:) }
    end
  end

  self.icon = "tabler/outline/briefcase"
  self.title = :slug
  self.includes = [:company]

  def fields
    field :id, as: :id
    field :title, as: :text, link_to_record: true
    field :company, as: :belongs_to
    field :status, as: :select, enum: ::Job.statuses, readonly: true, help: "Changed by the Approve, Hold and Archive actions"
    field :suggested_decision, as: :select, enum: ::Job.suggested_decisions, readonly: true,
      help: "From the automated review of the posting. Approve, Hold or Archive the job yourself"
    field :suggested_reason, as: :textarea, readonly: true, hide_on: :index
    field :ruby_requirement, as: :select, enum: ::Job.ruby_requirements, include_blank: true, hide_on: :index, name: "Ruby is", help: "What the recruiter said when they added the job"
    field :location, as: :text
    field :salary, as: :text
    field :posted_on, as: :date
    field :employment_type, as: :text, hide_on: :index, help: ::Job::EMPLOYMENT_TYPES.join(", ")
    field :chips, as: :tags, hide_on: :index, suggestions: ::Job::CHIPS, enforce_suggestions: true
    field :entry_level, as: :boolean, hide_on: :index, nullable: true, help: "Empty: read from the title"
    field :featured, as: :boolean, hide_on: :index
    field :description, as: :textarea, hide_on: :index
    field :url, as: :text, hide_on: :index
    field :tracking_query, as: :text, hide_on: :index, placeholder: ::Job::DEFAULT_TRACKING_QUERY,
      help: "Added to the Apply link, for example utm_source=sfruby&utm_campaign=winter. Blank: #{::Job::DEFAULT_TRACKING_QUERY}. Keep it out of the URL, which the daily scan reads"
    field :slug, as: :text, hide_on: :index
    field :hold_reason, as: :textarea, readonly: true, hide_on: :index
    field :archived_at, as: :date_time, readonly: true, hide_on: :index
    field :archive_reason, as: :textarea, readonly: true, hide_on: :index
    field :replaced_by, as: :belongs_to, readonly: true, hide_on: :index
    field :board_posting_id, as: :text, readonly: true, hide_on: :index, help: "The posting's id on its board, for a job the board scan proposed"
    field :review_attempted_at, as: :date_time, readonly: true, hide_on: :index, help: "With no suggested decision: the last review failed or its board did not answer"
    field :gone_from_board_at, as: :date_time, readonly: true, hide_on: :index, help: "When the daily scan stopped finding the posting. The job is off /jobs from then on, and returns if the posting does. Archive it once the role is closed"
  end

  def filters
    filter StatusFilter
    filter SuggestedDecisionFilter
    filter GoneFromBoardFilter
  end

  def actions
    action ApproveAction
    action HoldAction
    action ArchiveAction
  end
end
