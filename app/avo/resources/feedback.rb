class Avo::Resources::Feedback < Avo::BaseResource
  class ReadFilter < Avo::Filters::SelectFilter
    extend Avo::LinkedFilter

    self.name = "Read"

    def apply(_request, query, value) = (value == "unread") ? query.unread : query.where.not(read_at: nil)

    def options = {unread: "Unread", read: "Read"}
  end

  class MarkReadAction < Avo::BaseAction
    self.name = "Mark as read"
    self.message = "Takes it off the unread list of the product review."

    def handle(query:, **)
      query.each(&:mark_read)
      succeed "Marked as read"
    end
  end

  self.icon = "tabler/outline/message-circle"
  self.includes = %i[user theme]
  self.default_sort_column = :created_at

  def fields
    field :id, as: :id, link_to_record: true
    field :created_at, as: :date_time, readonly: true
    field :kind, as: :text, readonly: true
    field :question, as: :text, readonly: true
    field :message, as: :textarea, readonly: true, show_on: :index
    field :theme, as: :belongs_to
    field :audience, as: :text, readonly: true
    field :user, as: :belongs_to, readonly: true
    field :page, as: :text, readonly: true, hide_on: :index
    field :read_at, as: :date_time, readonly: true
  end

  def filters
    filter ReadFilter
  end

  def actions
    action MarkReadAction
  end
end
