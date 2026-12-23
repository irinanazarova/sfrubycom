require "rails_helper"

describe CheckIn do
  describe ".of_emails" do
    let!(:check_in) { create(:check_in, email: "ada@example.com") }

    before { create(:check_in, email: "grace@example.com") }

    it "finds the check-ins of an address, written in any case" do
      expect(described_class.of_emails([" Ada@Example.com "])).to contain_exactly(check_in)
    end

    it "still finds the check-ins kept under the first digest key" do
      key = Rails.application.key_generator.generate_key("check_ins/email_digest")

      expect(check_in.email_digest).to eq(OpenSSL::HMAC.hexdigest("SHA256", key, "ada@example.com"))
    end

    it "keeps no address" do
      expect(check_in.attributes.values.join(" ")).not_to include("ada")
    end
  end

  describe ".due_gatherings" do
    let(:now) { Time.zone.local(2026, 12, 22, 12) }

    let!(:conference) { create(:conference, year: 2026, starts_on: Date.new(2026, 11, 10), luma_id: "evt-conf", check_ins_attempted_at: 2.days.ago(now)) }
    let!(:never_attempted) { create(:event, starts_at: 1.year.ago(now)) }

    before do
      create(:event, starts_at: 1.year.ago(now), check_ins_attempted_at: 2.days.ago(now), check_ins_imported_at: 2.days.ago(now))
      create(:event, starts_at: 1.year.ago(now), check_ins_attempted_at: 2.hours.ago(now))
      create(:event, starts_at: 1.day.from_now(now))
      create(:conference, year: 2025, starts_on: Date.new(2025, 11, 19), luma_id: nil)
    end

    it "takes the ended gatherings that were never imported, the least recently attempted first" do
      expect(described_class.due_gatherings(now:)).to eq([never_attempted, conference])
    end

    it "takes a gathering of the last week again, once a day" do
      recent = create(:event, starts_at: 3.days.ago(now), check_ins_attempted_at: 25.hours.ago(now), check_ins_imported_at: 25.hours.ago(now))
      create(:event, starts_at: 3.days.ago(now), check_ins_attempted_at: 2.hours.ago(now), check_ins_imported_at: 2.hours.ago(now))

      expect(described_class.due_gatherings(now:)).to eq([never_attempted, conference, recent])
    end
  end
end
