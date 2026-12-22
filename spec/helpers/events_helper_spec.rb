require "rails_helper"

describe EventsHelper do
  describe "#registration_status" do
    it "counts the spots while registration is open" do
      expect(helper.registration_status(build(:event, registration_open: true, spots_remaining: 1))).to eq("1 spot left")
      expect(helper.registration_status(build(:event, registration_open: true, spots_remaining: 0))).to eq("Fully booked")
      expect(helper.registration_status(build(:event, registration_open: true, spots_remaining: nil))).to eq("Registration open")
      expect(helper.registration_status(build(:event, registration_open: false, spots_remaining: 5))).to be_nil
    end
  end
end
