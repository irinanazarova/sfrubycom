class Avo::Resources::ApiToken < Avo::BaseResource
  class IssueAction < Avo::BaseAction
    self.name = "Issue API token"
    self.standalone = true
    self.visible = -> { view.index? }
    self.message = "Issues a token for bin/sfruby, in your name. It is shown once: copy it before you close the message."

    def fields
      field :name, as: :text, required: true, help: "Who or what uses it: \"Claude Code on Ada's laptop\", \"Job board scan\""
    end

    def handle(fields:, **)
      token = ::ApiToken.new(user: current_user, name: fields[:name])
      return error(token.errors.full_messages.to_sentence) unless token.save

      succeed "Token for #{token.name}: #{token.plain_token}", timeout: :forever
    end
  end

  class RevokeAction < Avo::BaseAction
    self.name = "Revoke"
    self.message = "The token stops working at once. Its changes stay in the history."

    def handle(query:, **)
      query.each(&:revoke!)
      succeed "Revoked"
    end
  end

  self.icon = "tabler/outline/key"

  def fields
    field :id, as: :id
    field :name, as: :text, readonly: true, link_to_record: true
    field :user, as: :belongs_to, readonly: true
    field :last_used_at, as: :date_time, readonly: true
    field :revoked_at, as: :date_time, readonly: true
    field :created_at, as: :date_time, readonly: true
    field :revisions, as: :has_many
  end

  def actions
    action IssueAction
    action RevokeAction
  end
end
