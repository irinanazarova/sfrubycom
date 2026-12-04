class Astro::HostsImport
  ORGANIZERS = %w[evilmartians].freeze
  NOT_PRODUCT_COMPANIES = %w[ycombinator].freeze
  RUBY_PRODUCT_TAG = /\ABuilt with (?:Rails|Ruby)\z/

  def initialize(astro: AstroData.new(root: AstroConfig.root_path))
    @astro = astro
  end

  def call
    hosts = astro.read("src/data/hosts.js", export: "hosts").values.reject { ORGANIZERS.include?(it["id"]) }
    HostProfile.joins(:company).where(company: {slug: ORGANIZERS}).destroy_all
    companies = hosts.map { import(it) }
    Astro::CompanyAliases.new.call
    companies
  end

  private

  attr_reader :astro

  def import(host)
    company = Company.identify(host["name"]) || Company.find_or_initialize_by(slug: host["id"])
    company.update!(company_facts(company, host))
    attach_logo(company, host["logo"])
    (company.host_profile || company.build_host_profile).update!(profile_attributes(host))
    import_open_source(company, host["openSource"].to_a)
    company
  end

  def company_facts(company, host)
    {
      name: company.name.presence || host["name"],
      url: company.url.presence || host["url"],
      founded_year: company.founded_year || host["founded"]&.to_i,
      description: company.description.presence || host["summary"],
      ruby_product: company.ruby_product || ruby_product?(host)
    }
  end

  def ruby_product?(host) = RUBY_PRODUCT_TAG.match?(host["tag"].to_s) && NOT_PRODUCT_COMPANIES.exclude?(host["id"])

  def profile_attributes(host)
    {
      summary: host["summary"],
      ruby_connection: host["rubyConnection"],
      tag: host["tag"],
      founders: host["founders"],
      leadership: host["leadership"],
      product: host["product"],
      history: host["history"],
      ruby_ecosystem: host["rubyEcosystem"],
      ruby_source_url: host.dig("rubySource", "url"),
      ruby_source_label: host.dig("rubySource", "label")
    }
  end

  def import_open_source(company, projects)
    projects.each_with_index do |project, position|
      company.open_source_projects.find_or_initialize_by(name: project["name"])
        .update!(url: project["url"], description: project["desc"], position:)
    end
    company.open_source_projects.where.not(name: projects.pluck("name")).delete_all
  end

  def attach_logo(company, path)
    return if company.logo.attached? || path.blank?

    image = astro.public_image(path) or return
    company.logo.attach(io: image.io, filename: image.filename)
  end
end
