class ConferencePagesController < ApplicationController
  def conference_2026
    @conference = Conference.find_by!(year: 2026)
    @schedule = Conference::Schedule.new(@conference)
    @selected_day = @schedule.selected_day(params[:speaker])
    @tiers = @conference.sponsor_tiers.includes(sponsorships: {company: {logo_attachment: :blob}})
    @crew = @conference.crew_members.by_name
    @next_conference = @conference.next
  end
end
