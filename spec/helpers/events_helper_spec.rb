require "rails_helper"

describe EventsHelper do
  describe "#registration_status" do
    it "counts the spots left, else says registration is open" do
      expect(helper.registration_status(build(:event, spots_remaining: 1, registration_open: true))).to eq("1 spot left")
      expect(helper.registration_status(build(:event, spots_remaining: 0, registration_open: true))).to eq("Registration open")
      expect(helper.registration_status(build(:event, spots_remaining: nil, registration_open: false))).to be_nil
    end
  end

  describe "#short_date_range" do
    it "names the month once when the dates share it" do
      expect(helper.short_date_range(Date.new(2027, 9, 9), Date.new(2027, 9, 9))).to eq("Sep 9")
      expect(helper.short_date_range(Date.new(2027, 9, 9), Date.new(2027, 9, 10))).to eq("Sep 9–10")
      expect(helper.short_date_range(Date.new(2027, 9, 30), Date.new(2027, 10, 1))).to eq("Sep 30–Oct 1")
    end
  end
end
