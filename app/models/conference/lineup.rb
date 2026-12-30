class Conference::Lineup
  Entry = Data.define(:person, :appearances) do
    def keynote? = talks.any?(&:keynote?)

    def startup_demo? = talks.any?(&:demo?)

    def talks = appearances.map(&:talk)

    def company = appearances.filter_map(&:company).first

    def role = appearances.filter_map(&:role).first

    def sprite = appearances.map(&:sprite).find(&:attached?)

    def bio = appearances.filter_map(&:bio).first
  end

  attr_reader :conference

  def initialize(conference)
    @conference = conference
  end

  def entries
    @entries ||= Talk::Speaker.where(talk: conference.talks)
      .includes(:company, sprite_attachment: :blob, talk: [:schedule_slot, :conference, speakers: :person], person: {photo_attachment: :blob})
      .group_by(&:person).map { |person, appearances| Entry.new(person:, appearances:) }
      .sort_by { [it.keynote? ? 0 : 1, it.person.name.downcase] }
  end
end
