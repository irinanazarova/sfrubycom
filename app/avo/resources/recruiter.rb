class Avo::Resources::Recruiter < Avo::BaseResource
  class RemoveAction < Avo::BaseAction
    self.name = "Remove"
    self.message = "The person cannot open the candidates of the company from now on. A new invitation lets them in again."

    def handle(query:, **)
      query.each(&:remove)
      succeed "Removed"
    end
  end

  self.icon = "tabler/outline/user-search"
  self.includes = [:company, {user: :emails}]

  def fields
    field :id, as: :id, link_to_record: true
    field :user, as: :belongs_to, readonly: true
    field :company, as: :belongs_to, readonly: true
    field(:work_address, as: :text, readonly: true, hide_on: :forms, help: "Blank: no confirmed address on a domain of the company, so no access")
    field :summary_frequency, as: :text, readonly: true
    field :removed_at, as: :date_time, readonly: true
    field :created_at, as: :date_time, readonly: true
  end

  def actions
    action RemoveAction
  end
end
