class Introduction < ApplicationRecord
  STATUSES = %w[requested passed_on declined withdrawn].freeze
  OPEN_STATUSES = %w[requested passed_on].freeze
  STAGES = %w[to_review in_conversation interviewing hired not_a_match].freeze
  OUTCOMES = %w[no_answer talked interviewed hired].freeze
  MEETING_OUTCOMES = (OUTCOMES - %w[no_answer]).freeze
  OUTCOME_REQUEST_DELAY = 2.weeks
  NOTE_MAX_LENGTH = 1_000
  COMPANY_NOTE_MAX_LENGTH = 5_000

  belongs_to :user
  belongs_to :company
  belongs_to :job, optional: true
  has_many :stage_changes, class_name: "Introduction::StageChange", dependent: :delete_all, inverse_of: :introduction

  enum :status, STATUSES.index_with(&:itself), default: "requested", validate: true
  enum :stage, STAGES.index_with(&:itself), default: "to_review", prefix: true, validate: true
  enum :reported_outcome, OUTCOMES.index_with(&:itself), prefix: :reported, validate: {allow_nil: true}

  normalizes :note, with: -> { it.strip }
  normalizes :company_note, with: -> { it.strip.presence }
  normalizes :contact_email, :company_contact_email, with: -> { User.normalize_value_for(:email, it).presence }

  before_validation(on: :create) { assign_attributes(company: job.company, job_title: job.title) if job }

  validates :job_title, presence: true
  validates :note, presence: true, length: {maximum: NOTE_MAX_LENGTH}
  validates :contact_email, inclusion: {in: ->(introduction) { introduction.user.confirmed_addresses }}, if: -> { user && contact_email_about_to_be_used? }
  validates :company_contact_email, presence: true, on: :pass_on_by_email
  validates :company_note, length: {maximum: COMPANY_NOTE_MAX_LENGTH}
  validates :company_contact_email, format: {with: URI::MailTo::EMAIL_REGEXP}, allow_nil: true
  validates :reported_outcome, presence: true, if: :outcome_reported_at?
  validates :job_id, uniqueness: {scope: :user_id, conditions: -> { open }}, on: :create
  validate :job_listed, :profile_has_headline, on: :create

  scope :open, -> { where(status: OPEN_STATUSES) }
  scope :in_cabinet, -> { passed_on.where(company_contact_email: nil) }
  scope :passed_on_between, ->(after, up_to) { where(arel_table[:passed_on_at].gt(after)).where(passed_on_at: ..up_to) }
  scope :newest_first, -> { order(created_at: :desc, id: :desc) }
  scope :outcome_request_due, ->(now = Time.current) { passed_on.where(outcome_requested_at: nil, reported_outcome: nil, passed_on_at: ..now - OUTCOME_REQUEST_DELAY) }

  delegate :profile, to: :user

  def open? = OPEN_STATUSES.include?(status)

  def pass_on_by_email(company_contact_email:, at: Time.current)
    with_lock do
      next false unless requested?

      assign_attributes(status: "passed_on", company_contact_email:, passed_on_at: at)
      save(context: :pass_on_by_email)
    end
  end

  def pass_on_to_cabinet(at: Time.current)
    with_lock { requested? && company.cabinet_open? && update(status: "passed_on", passed_on_at: at) }
  end

  def review(by:, note_version: company_note_version, **changes)
    with_lock do
      next false unless passed_on?
      next refuse_note(changes) if changes.key?(:company_note) && note_version != company_note_version
      next false unless update(changes)

      stage_changes.create!(stage:, user: by) if saved_change_to_stage?
      true
    end
  end

  def company_note_version = Digest::SHA256.hexdigest(company_note_in_database.to_s)

  def decline(at: Time.current)
    with_lock { requested? && update(status: "declined", declined_at: at) }
  end

  def withdraw(at: Time.current)
    with_lock { open? && update(status: "withdrawn", withdrawn_at: at) }
  end

  def record_outcome_request(at: Time.current)
    with_lock { passed_on? && outcome_requested_at.nil? && update(outcome_requested_at: at) }
  end

  def report_outcome(outcome, at: Time.current)
    with_lock { passed_on? && update(reported_outcome: outcome, outcome_reported_at: met_company? ? outcome_reported_at : at) }
  end

  def met_company? = MEETING_OUTCOMES.include?(reported_outcome)

  def shared_gatherings = shares_attendance? ? user.attended_gatherings : []

  private

  def refuse_note(changes)
    assign_attributes(changes)
    errors.add(:company_note, :changed_meanwhile, saved: company_note_in_database)
    false
  end

  def contact_email_about_to_be_used? = new_record? || will_save_change_to_status?(to: "passed_on")

  def job_listed
    errors.add(:job, :not_listed) unless job&.listed?
  end

  def profile_has_headline
    errors.add(:base, :profile_without_headline) if user && !user.profile&.headline?
  end
end
