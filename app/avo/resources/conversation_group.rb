class Avo::Resources::ConversationGroup < Avo::BaseResource
  self.icon = "tabler/outline/messages"
  self.title = :title
  self.includes = [:schedule_block]

  def fields
    field :id, as: :id
    field :schedule_block, as: :belongs_to, help: "The talks block that the group runs next to"
    field :audience, as: :select, enum: ::ConversationGroup.audiences, include_blank: true
    field :title, as: :text, link_to_record: true
    field :host_names, as: :tags, help: "Empty: the schedule says the host is to be confirmed"
  end
end
