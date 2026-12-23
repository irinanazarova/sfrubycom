class Avo::Resources::Invitation < Avo::BaseResource
  class RevokeAction < Avo::BaseAction
    self.name = "Revoke"
    self.message = "The link stops working at once. An account that joined with it stays."

    def handle(query:, **)
      query.each(&:revoke)
      succeed "Revoked"
    end
  end

  self.icon = "tabler/outline/mail-opened"
  self.title = :name
  self.includes = %i[person user company]
  self.default_sort_column = :created_at

  def fields
    field :id, as: :id
    field :name, as: :text, required: true, link_to_record: true, help: "How the page greets them"
    field(:link, as: :text, readonly: true, hide_on: :forms, copyable: true) { main_app.invitation_url(record.code) }
    field :audience, as: :select, enum: ::Invitation.audiences
    field :company, as: :belongs_to, searchable: false, required: false, help: "Only for a recruiter: they join with a work address on a domain of this company, so add the domain to the company first"
    field :person, as: :belongs_to, searchable: false, help: "For a speaker: their talks go on the profile. Needs the GitHub login"
    field :github_login, as: :text, required: false, name: "GitHub login", help: "For an engineer: only this GitHub account can use the invitation. Blank: anyone with the link"
    field :user, as: :belongs_to, readonly: true, hide_on: :forms
    field :accepted_at, as: :date_time, readonly: true, hide_on: :forms
    field :expires_at, as: :date_time, required: false, help: "Blank: #{::Invitation::TTL.in_days.to_i} days from now"
    field :revoked_at, as: :date_time, readonly: true, hide_on: :forms
  end

  def actions
    action RevokeAction
  end
end
