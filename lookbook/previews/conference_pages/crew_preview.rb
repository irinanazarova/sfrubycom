module ConferencePages
  class CrewPreview < ApplicationViewComponentPreview
    layout "lookbook/archive_preview"
    self.default_preview_template = "conference_pages/crew_preview/default"

    # @!group States
    def names_without_sprites = render_with(members: ["Irina Nazarova", "Amanda Kinney", "Vova Dementyev", "Travis Turner"].map do
      Conference::CrewMember.new(person: Person.new(name: it, slug: it.parameterize), role: "organizer", cloud_card_url: "https://cloud.example.com/#{it.parameterize}")
    end)
    # @!endgroup
  end
end
