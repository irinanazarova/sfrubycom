class Conference::Room
  BIG_TEAM_ATTENDEES = 4
  BIG_ISLANDS_PER_BAND = 3
  PEOPLE_PER_ROW = 7
  HEADLINE_SPONSOR_WEIGHT = 1.2
  SIZE_BY_MIN_ATTENDEES = {8 => "xl", BIG_TEAM_ATTENDEES => "lg", 3 => "md", Conference::Team::MIN_ATTENDEES => "sm"}.freeze

  Island = Data.define(:team, :headline_sponsor, :organizers) do
    delegate :company, :attendees_count, to: :team

    def headline_sponsor? = headline_sponsor

    def organizers? = organizers

    def size = SIZE_BY_MIN_ATTENDEES.find { |min_attendees, _| attendees_count >= min_attendees }.last

    def weight = attendees_count * (headline_sponsor? ? HEADLINE_SPONSOR_WEIGHT : 1)

    def big? = attendees_count >= BIG_TEAM_ATTENDEES

    def rows
      cards = team.cloud_cards.to_a
      empty_seats = Array.new([attendees_count - cards.size, 0].max)
      people = cards + empty_seats
      rows_count = people.size.ceildiv(PEOPLE_PER_ROW)
      people.each_slice(people.size.ceildiv(rows_count)).to_a.reverse
    end
  end

  Band = Data.define(:islands, :big) do
    def big? = big
  end

  def self.of(conference)
    new(teams: conference.teams.includes(:company, cloud_cards: {sprite_attachment: :blob}),
      headline_sponsor_ids: conference.sponsorships.merge(SponsorTier.headline).pluck(:company_id),
      organizer_ids: conference.sponsorships.merge(SponsorTier.organizing).pluck(:company_id))
  end

  def initialize(teams:, headline_sponsor_ids: [], organizer_ids: [])
    @teams = teams
    @headline_sponsor_ids = headline_sponsor_ids
    @organizer_ids = organizer_ids
  end

  def any? = islands.any?

  def bands
    @bands ||= begin
      big, small = islands.partition(&:big?)
      [
        Band.new(islands: small.select.with_index { |_, index| index.even? }, big: false),
        *big.each_slice(BIG_ISLANDS_PER_BAND).to_a.reverse.map { Band.new(islands: it, big: true) },
        Band.new(islands: small.select.with_index { |_, index| index.odd? }, big: false)
      ].reject { it.islands.empty? }.map { it.with(islands: biggest_in_the_middle(it.islands)) }
    end
  end

  private

  attr_reader :teams, :headline_sponsor_ids, :organizer_ids

  def islands
    @islands ||= teams.map { |team|
      Island.new(team:, headline_sponsor: headline_sponsor_ids.include?(team.company_id), organizers: organizer_ids.include?(team.company_id))
    }.sort_by { [-it.weight, -it.attendees_count, -it.team.cloud_cards.size, it.company.name.downcase] }
  end

  def biggest_in_the_middle(islands) = islands.each_with_index.reduce([]) { |row, (island, index)| index.odd? ? [island, *row] : [*row, island] }
end
