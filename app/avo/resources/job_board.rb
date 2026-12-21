class Avo::Resources::JobBoard < Avo::BaseResource
  self.icon = "tabler/outline/radar"
  self.title = :org
  self.includes = [:company]

  def fields
    field :id, as: :id
    field :kind, as: :select, options: ::JobBoard::KINDS.index_by(&:humanize), help: "The applicant tracking system"
    field :org, as: :text, link_to_record: true, help: "The board's name in its URL: jobs.ashbyhq.com/<org>"
    field :url, as: :text, as_html: true, only_on: [:index, :show] do
      link_to record.url, record.url, target: "_blank", rel: "noopener"
    end
    field :company, as: :belongs_to
    field :evidence, as: :textarea, hide_on: :index, help: "The posting that shows the company builds with Ruby, for a board that no job links to"
    field :scanned_at, as: :date_time, readonly: true, help: "The last answer from the board"
    field :failed_at, as: :date_time, readonly: true, help: "The last time the board did not answer: one that keeps failing usually moved or closed"
  end
end
