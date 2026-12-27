class Avo::Resources::Introduction < Avo::BaseResource
  class StatusFilter < Avo::Filters::SelectFilter
    extend Avo::LinkedFilter

    self.name = "Status"

    def apply(_request, query, status) = query.where(status:)

    def options = ::Introduction::STATUSES.index_with(&:humanize)
  end

  class PassOnAction < Avo::BaseAction
    self.name = "Introduce by email"
    self.message = "Sends one email to the company contact and the person together, signed with your name."

    def fields
      field :company_contact_email, as: :text, required: true, help: "The person at the company who gets the introduction"
    end

    def handle(query:, fields:, current_user:, **)
      return error("Select the requests of one company: they all go to the same contact") if query.map(&:company_id).uniq.many?
      return error("#{query.first.company.name} has recruiters here. Pass the request on to the recruiters") if query.first&.company&.cabinet_open?

      query.each do |introduction|
        if introduction.pass_on_by_email(company_contact_email: fields[:company_contact_email])
          IntroductionMailer.with(introduction:, organizer: current_user).introduction.deliver_later
          succeed "Introduced #{introduction.user.name} to #{introduction.company.name}"
        else
          error "Not introduced: #{introduction.user.name}. #{introduction.errors.full_messages.to_sentence.presence || "The request is #{introduction.status.humanize.downcase}"}"
        end
      end
    end
  end

  class PassOnToCabinetAction < Avo::BaseAction
    self.name = "Pass on to the recruiters"
    self.message = "The recruiters of the company see the request in their cabinet, and in their next summary. The person gets an email that says so."

    def handle(query:, **)
      query.each do |introduction|
        if introduction.pass_on_to_cabinet
          IntroductionMailer.with(introduction:).passed_on_to_cabinet.deliver_later
          succeed "Passed on: #{introduction.user.name}"
        else
          error "Not passed on: #{introduction.user.name}. #{introduction.errors.full_messages.to_sentence.presence || refusal_reason(introduction)}"
        end
      end
    end

    private

    def refusal_reason(introduction)
      introduction.requested? ? "The company has no active recruiter" : "The request is #{introduction.status.humanize.downcase}"
    end
  end

  class DeclineAction < Avo::BaseAction
    self.name = "Decline"
    self.message = "The person gets a kind email that this introduction will not happen. The company learns nothing."

    def handle(query:, **)
      query.each do |introduction|
        if introduction.decline
          IntroductionMailer.with(introduction:).declined.deliver_later
          succeed "Declined: #{introduction.user.name}"
        else
          error "Not declined: #{introduction.user.name}. The request is #{introduction.status.humanize.downcase}"
        end
      end
    end
  end

  self.icon = "tabler/outline/users-plus"
  self.title = :job_title
  self.includes = %i[user company job]
  self.default_sort_column = :created_at

  def fields
    field :id, as: :id, link_to_record: true
    field :user, as: :belongs_to, readonly: true
    field :company, as: :belongs_to, readonly: true
    field :job_title, as: :text, readonly: true
    field(:job_state, as: :text, readonly: true, hide_on: :forms) { record.job&.listed? ? "On the board" : "Closed" }
    field(:recruiters_here, as: :boolean, only_on: :show) { record.company.cabinet_open? }
    field :status, as: :text, readonly: true
    field :note, as: :textarea, readonly: true, hide_on: :index
    field :contact_email, as: :text, readonly: true, hide_on: :index, help: "The address the person chose for the company"
    field :shares_attendance, as: :boolean, readonly: true, hide_on: :index
    field :company_contact_email, as: :text, readonly: true, hide_on: :index
    field :stage, as: :text, readonly: true
    field :company_note, as: :textarea, readonly: true, hide_on: :index
    field :created_at, as: :date_time, readonly: true
    field :passed_on_at, as: :date_time, readonly: true, hide_on: :index
    field :reported_outcome, as: :text, readonly: true
  end

  def filters
    filter StatusFilter
  end

  def actions
    action PassOnAction
    action PassOnToCabinetAction
    action DeclineAction
  end
end
