class Avo::Resources::Talk < Avo::BaseResource
  self.icon = "tabler/outline/microphone"
  self.title = :title
  self.includes = [:event, :conference, :company]

  def fields
    field :id, as: :id
    field :title, as: :text, help: "Shown until the speaker publishes a title in the CFP app"
    field :cfp_title, as: :text, readonly: true, hide_on: :index, help: "From the CFP app"
    field :kind, as: :select, enum: ::Talk.kinds
    field :conference, as: :belongs_to
    field :event, as: :belongs_to
    field :company, as: :belongs_to, help: "The startup a demo is about"
    field :description, as: :textarea, hide_on: :index
    field :people, as: :has_many, through: :speakers
  end
end
