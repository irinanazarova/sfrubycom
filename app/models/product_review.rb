class ProductReview
  WEEKS_SHOWN = 6

  Metric = Data.define(:name, :records, :person_column, :time_column) do
    def initialize(person_column: :user_id, time_column: :created_at, **) = super
  end

  Row = Data.define(:metric, :people_counts) do
    def last_week_count = people_counts.second

    def week_before_count = people_counts.third
  end

  def initialize(today: ProductEvent.today, weeks_count: WEEKS_SHOWN)
    @weeks = Array.new(weeks_count) { |weeks_ago| today.beginning_of_week - weeks_ago.weeks }
  end

  attr_reader :weeks

  def funnel(audience) = metrics(audience).map { Row.new(metric: it.name, people_counts: people_by_week(it)) }

  def totals
    {
      accounts: members.count,
      public_profiles: User::Profile.published.where(user: members).count,
      open_invitations: Invitation.open.count,
      job_alerts: JobAlert.where(user: members).count
    }
  end

  private

  def members = User.where(admin: false)

  def metrics(audience)
    people = people_of(audience)
    [
      Metric.new(name: "invited", records: Invitation.where(audience:), person_column: :id),
      Metric.new(name: "joined", records: people, person_column: :id),
      Metric.new(name: "visited", records: ProductEvent.visits.where(user: people)),
      *((audience == "recruiter") ? recruiter_metrics(people) : engineer_metrics(people)),
      Metric.new(name: "gave_feedback", records: Feedback.where(user: people))
    ]
  end

  def people_of(audience)
    return members.where(audience:) unless audience == "recruiter"

    members.where(audience:).or(members.where(id: Recruiter.select(:user_id)))
  end

  def engineer_metrics(people)
    [
      Metric.new(name: "saved_job", records: JobMark.saved.where(user: people)),
      Metric.new(name: "clicked_apply", records: ProductEvent.apply_clicks.where(user: people)),
      Metric.new(name: "applied", records: JobMark.applied.where(user: people)),
      Metric.new(name: "asked_introduction", records: Introduction.where(user: people)),
      Metric.new(name: "introduced", records: Introduction.where(user: people), time_column: :passed_on_at),
      Metric.new(name: "met_company", records: Introduction.where(user: people, reported_outcome: Introduction::MEETING_OUTCOMES), time_column: :outcome_reported_at)
    ]
  end

  def recruiter_metrics(people)
    stage_changes = Introduction::StageChange.where(user: people)
    [
      Metric.new(name: "opened_candidate", records: ProductEvent.candidate_views.where(user: people)),
      Metric.new(name: "moved_candidate", records: stage_changes),
      Metric.new(name: "hired_candidate", records: stage_changes.where(stage: "hired")),
      Metric.new(name: "changed_job", records: Revision.where(user: people, record_type: "Job"))
    ]
  end

  def people_by_week(metric)
    since = weeks.last.in_time_zone(AppConfig.time_zone)
    people = metric.records.where(metric.time_column => since..).pluck(metric.time_column, metric.person_column)
      .group_by { |time, _| time.in_time_zone(AppConfig.time_zone).to_date.beginning_of_week }
    weeks.map { |week| people.fetch(week, []).map(&:last).uniq.size }
  end
end
