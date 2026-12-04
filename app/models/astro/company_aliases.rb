class Astro::CompanyAliases
  SPELLINGS = {
    "academia" => ["Academia.edu"],
    "angellist" => ["AngelList Founders Cafe"],
    "chime" => ["Chime HQ", "Chime's San Francisco Headquarters"],
    "cisco" => ["Cisco Meraki", "Cisco Meraki HQ"],
    "github" => ["GitHub HQ"],
    "newrelic" => ["New Relic"],
    "planetscale" => ["PlanetScale 🪐"],
    "productboard" => ["Productboard HQ"],
    "persona" => ["Persona HQ"],
    "sentry" => ["Sentry HQ"],
    "ycombinator" => ["YC"],
    "evilmartians" => ["Evil Martians"],
    "fin" => ["Fin (ex Intercom)"]
  }.freeze

  def call
    SPELLINGS.each do |slug, spellings|
      company = Company.find_by(slug:) or next
      spellings.each { company.aliases.find_or_create_by!(name: Company::Alias.normalize_value_for(:name, it)) }
    end
  end
end
