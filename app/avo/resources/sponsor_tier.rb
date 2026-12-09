class Avo::Resources::SponsorTier < Avo::BaseResource
  self.icon = "tabler/outline/coin"
  self.title = :name
  self.includes = [:conference]
  self.default_sort_column = :position

  def fields
    field :id, as: :id
    field :name, as: :text, link_to_record: true, help: "The heading of the tier on the sponsor wall"
    field :conference, as: :belongs_to
    field :position, as: :number, help: "The order on the sponsor wall: lower comes first"
    field :job_board, as: :boolean, help: "Its sponsors' jobs come first on the job board"
    field :organizers, as: :boolean, hide_on: :index, help: "The organizers' tier: on the wall, but not counted as sponsors"
    field :logo_size, as: :select, options: ::SponsorTier::LOGO_SIZES.index_by(&:itself), hide_on: :index,
      help: "The size of the logo cards: xl for the top tier, xs for the smallest"
    field :heading_tone, as: :select, options: ::SponsorTier::HEADING_TONES.index_by(&:humanize), hide_on: :index
    field :shares_row, as: :boolean, hide_on: :index, help: "Shares a row of the wall with the next tiers that share one, instead of a row of its own"
    field :sponsorships, as: :has_many
  end
end
