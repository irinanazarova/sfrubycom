class ProductReview
  WEEKS_SHOWN = 6

  Metric = Data.define(:name, :records, :person_column)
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
    people = members.where(audience:)
    [
      Metric.new("invited", Invitation.where(audience:), :id),
      Metric.new("joined", people, :id),
      Metric.new("visited", ProductEvent.visits.where(user: people), :user_id),
      Metric.new("saved_job", JobMark.saved.where(user: people), :user_id),
      Metric.new("clicked_apply", ProductEvent.apply_clicks.where(user: people), :user_id),
      Metric.new("applied", JobMark.applied.where(user: people), :user_id),
      Metric.new("gave_feedback", Feedback.where(user: people), :user_id)
    ]
  end

  def people_by_week(metric)
    since = weeks.last.in_time_zone(AppConfig.time_zone)
    people = metric.records.where(created_at: since..).pluck(:created_at, metric.person_column)
      .group_by { |created_at, _| created_at.in_time_zone(AppConfig.time_zone).to_date.beginning_of_week }
    weeks.map { |week| people.fetch(week, []).map(&:last).uniq.size }
  end
end
