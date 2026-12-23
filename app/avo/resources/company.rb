class Avo::Resources::Company < Avo::BaseResource
  include Avo::FoundBySlug

  self.icon = "tabler/outline/building"
  self.title = :name
  self.includes = []
  self.attachments = [:logo, :logo_on_dark]

  def fields
    field :id, as: :id
    field :logo, as: :file, is_image: true, accept: "image/png,image/jpeg,image/webp"
    field :logo_on_dark, as: :file, is_image: true, accept: "image/png,image/jpeg,image/webp", hide_on: :index, name: "Logo on dark",
      help: "The brand's own file for a dark background. The sponsor ticker on the home page shows it as it is; without it, the ticker turns the logo white"
    field :name, as: :text, link_to_record: true
    field :slug, as: :text, help: "The address of the company on the site: lowercase words joined by dashes"
    field :url, as: :text
    field :ruby_product, as: :boolean, name: "Ruby product", help: "A product company whose product runs on Ruby"
    field :startups_on_rails_interview, as: :boolean, name: "Startups on Rails interview", hide_on: :index,
      help: "Someone from it gave a Startups on Rails interview: a Ruby product with an interview is on /startups"
    field :yc, as: :boolean, name: "YC"
    field :description, as: :textarea, hide_on: :index
    field :founded_year, as: :number, hide_on: :index
    field :funding_stage, as: :select, options: Company::FUNDING_STAGES.index_by(&:humanize), include_blank: true
    field :funding, as: :text, help: "As the source puts it: \"$4.4M seed\", \"$56M total\", \"Bootstrapped\""
    field :funding_url, as: :text, hide_on: :index
    field :valuation_usd, as: :number, name: "Valuation (USD)", help: "1000000000 is $1B, a unicorn"
    field :valuation_url, as: :text, hide_on: :index
    field :news, as: :text, hide_on: :index
    field :news_url, as: :text, hide_on: :index
    field :industry, as: :text, hide_on: :index, help: "The industry filter of the job board: \"Fintech\", \"AI / Dev Tools\""
    field :growth_stage, as: :select, options: Company::GROWTH_STAGES.index_by(&:humanize), include_blank: true, hide_on: :index,
      help: "The stage filter of the job board"
    field :logo_shape, as: :select, options: Company::LOGO_SHAPES.index_by(&:humanize), include_blank: true, hide_on: :index,
      help: "Blank for most logos. Wide: a mark and two words on one line, kept narrower on the sponsor wall. Tall: characters above a wordmark, drawn taller"
    field :host_profile, as: :has_one
    field :aliases, as: :has_many, use_resource: Avo::Resources::CompanyAlias
    field :domains, as: :has_many, use_resource: Avo::Resources::CompanyDomain
    field :recruiters, as: :has_many
    field :jobs, as: :has_many
    field :sponsorships, as: :has_many
  end
end
