module Archive
  class RoomPreview < ApplicationViewComponentPreview
    layout "lookbook/archive_preview"
    self.default_preview_template = "archive/room_preview/default"

    # @!group States
    def on_the_2026_sponsor_page = render_with(room: build_room, title: "Ruby companies in the room")

    def without_teams = render_with(room: Conference::Room.new(teams: []), title: "Ruby companies in the room")
    # @!endgroup

    private

    def build_room
      teams = {"Evil Martians" => 13, "Persona" => 7, "Hack Club" => 6, "Gusto" => 5, "Cisco" => 4, "Tern" => 3, "Chime" => 2, "thoughtbot" => 2}
        .each_with_index.map { |(name, attendees_count), id| Conference::Team.new(company: Company.new(id:, name:), company_id: id, attendees_count:) }
      company_ids = teams.to_h { [it.company.name, it.company_id] }
      Conference::Room.new(teams:, headline_sponsor_ids: company_ids.values_at("Persona", "Gusto"), organizer_ids: company_ids.values_at("Evil Martians"))
    end
  end
end
