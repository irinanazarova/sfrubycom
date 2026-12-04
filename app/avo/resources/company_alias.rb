class Avo::Resources::CompanyAlias < Avo::BaseResource
  self.model_class = "Company::Alias"
  self.icon = "tabler/outline/tags"
  self.title = :name
  self.includes = [:company]

  def fields
    field :id, as: :id
    field :name, as: :text, help: "Another spelling of the company's name. Stored lowercase, without Inc or LLC"
    field :company, as: :belongs_to
  end
end
