class Avo::Resources::Talk < Avo::BaseResource
  self.icon = "tabler/outline/microphone"
  self.title = :title
  self.includes = [:event, :conference, :company]

  def fields
    field :id, as: :id
    field :title, as: :text, help: "Shown when the CFP title is blank or a placeholder"
    field :cfp_title, as: :text, hide_on: :index, name: "CFP title", help: "The speaker's own title. The site shows it instead of the title"
    field :cfp_abstract, as: :textarea, hide_on: :index, name: "CFP abstract", help: "The speaker's own abstract. The site shows it instead of the description"
    field :kind, as: :select, enum: ::Talk.kinds
    field :conference, as: :belongs_to
    field :event, as: :belongs_to
    field :company, as: :belongs_to, help: "The startup a demo is about"
    field :description, as: :textarea, hide_on: :index
    field :people, as: :has_many, through: :speakers
  end
end
