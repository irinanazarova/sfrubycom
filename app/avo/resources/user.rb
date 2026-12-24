class Avo::Resources::User < Avo::BaseResource
  class InviteAction < Avo::BaseAction
    self.name = "Invite organizer"
    self.standalone = true
    self.visible = -> { view.index? }
    self.message = -> { "Sends an invitation link (valid for #{AppConfig.invitation_ttl_days} days). The user is created after they open the link and enter their name." }

    def fields
      field :email, as: :text, required: true
    end

    def handle(fields:, **)
      email = User.normalize_value_for(:email, fields[:email])

      return error("Enter one email address, without a name") unless URI::MailTo::EMAIL_REGEXP.match?(email)
      return error("A user with this email exists") if User.with_confirmed_address(email)

      token = Auth::RegistrationToken.generate(email, expires_in: AppConfig.invitation_ttl_days.days)
      UserMailer.with(email:).invitation(token).deliver_later

      succeed "Invitation sent to #{email}"
    end
  end

  self.icon = "tabler/outline/users"

  def fields
    field :id, as: :id
    field :email, as: :text, link_to_record: true
    field :name, as: :text
    field :audience, as: :select, enum: ::User.audiences
    field :admin, as: :boolean
    field(:impersonate, as: :text, name: "See the site", as_html: true, hide_on: :forms) do
      if UserPolicy.new(record, user: current_user).apply(:impersonate?)
        button_to("See as this person", main_app.impersonation_path, params: {user_id: record.id}, data: {turbo: false}, class: "underline cursor-pointer")
      end
    end
    field :people, as: :has_many
  end

  def actions
    action InviteAction
  end
end
