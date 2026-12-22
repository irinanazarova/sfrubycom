class Astro::CompanyAliases
  SPELLINGS = {
    "academia" => ["Academia.edu"],
    "angellist" => ["AngelList Founders Cafe"],
    "chime" => ["Chime HQ", "Chime's San Francisco Headquarters", "Chime Financial"],
    "cisco" => ["Cisco Meraki", "Cisco Meraki HQ"],
    "github" => ["GitHub HQ"],
    "newrelic" => ["New Relic"],
    "productboard" => ["Productboard HQ"],
    "persona" => ["Persona HQ"],
    "sentry" => ["Sentry HQ"],
    "ycombinator" => ["YC", "Y Combinator"],
    "evilmartians" => ["Evil Martians"],
    "fin" => ["Fin (ex Intercom)", "Fin by Intercom", "Intercom"],
    "chatwithwork" => ["Chat with Work"],
    "bemi" => ["Bemi AI"],
    "tend" => ["Tend Cash"],
    "aisquared" => ["AI Squared"],
    "temporal" => ["Temporal", "Temporal Technologies"],
    "one-medical" => ["One Medical", "Amazon One Medical"],
    "spinel" => ["Spinel", "Spinel Cooperative"],
    "coracomputer" => ["Cora Computer", "Cora"],
    "laravel-cloud" => ["Laravel Cloud", "Laravel"]
  }.freeze

  def call
    SPELLINGS.each do |slug, spellings|
      company = Company.find_or_create_by!(slug:) { it.name = spellings.first }
      spellings.each { company.aliases.find_or_create_by!(name: Company::Alias.normalize_value_for(:name, it)) }
    end
  end
end
