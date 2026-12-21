class Api::SponsorPackagesController < Api::RecordsController
  self.model = SponsorPackage
  self.writable_attributes = %i[conference_id name emoji price_usd price_label contact_label payment_url summary badge featured benefits position slots slots_claimed on_sale]
end
