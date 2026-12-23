class Avo::Resources::FeedbackTheme < Avo::BaseResource
  self.icon = "tabler/outline/messages"
  self.title = :title

  def fields
    field :id, as: :id
    field :title, as: :text, required: true, link_to_record: true, help: "The need in a few words: \"Alerts for remote jobs only\""
    field :status, as: :select, enum: ::FeedbackTheme.statuses
    field :feedbacks, as: :has_many
  end
end
