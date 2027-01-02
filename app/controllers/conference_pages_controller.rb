class ConferencePagesController < ApplicationController
  include GuestCached

  layout "archive"

  def conference_2026
    @conference = Conference.find_by!(year: 2026)
    @schedule = Conference::Schedule.new(@conference)
    @selected_day = @schedule.selected_day(params[:speaker])
    @tiers = @conference.sponsor_tiers.with_company_logos
    @crew = @conference.crew_members.by_name
    @next_conference = @conference.next

    respond_to do |format|
      format.html
      format.md { @teams = @conference.teams.includes(:company).order(attendees_count: :desc, id: :asc) }
    end
  end

  def speakers_2026
    @conference = Conference.find_by!(year: 2026)
    @lineup = Conference::Lineup.new(@conference)
  end

  def schedule_2025
    @conference = Conference.find_by!(year: 2025)
    @schedule = Conference::Schedule.new(@conference)
  end

  def speakers_2025
    @conference = Conference.find_by!(year: 2025)
    @lineup = Conference::Lineup.new(@conference)
  end
end
