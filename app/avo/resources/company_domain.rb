class Avo::Resources::CompanyDomain < Avo::BaseResource
  self.model_class = "Company::Domain"
  self.icon = "tabler/outline/at"
  self.title = :domain
  self.includes = [:company]

  def fields
    field :id, as: :id
    field :domain, as: :text, required: true, link_to_record: true, help: "What comes after @ in the work addresses of the company: gusto.com. A recruiter needs an address there"
    field :company, as: :belongs_to
  end
end
