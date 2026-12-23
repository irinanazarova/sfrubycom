require "rails_helper"

describe ProductReview do
  subject(:review) { described_class.new(today: Date.new(2026, 12, 23), weeks_count: 2) }

  describe "#funnel" do
    let(:people_counts) { review.funnel("engineer").to_h { [it.metric, it.people_counts] } }

    before do
      ada = create(:user, created_at: Time.utc(2026, 12, 16))
      grace = create(:user, created_at: Time.utc(2026, 12, 21, 7))
      create(:user, :admin, created_at: Time.utc(2026, 12, 22))
      create(:user, audience: "recruiter", created_at: Time.utc(2026, 12, 22))
      create_list(:job_mark, 2, user: ada, kind: "applied", created_at: Time.utc(2026, 12, 22))
      create(:job_mark, user: grace, kind: "applied", created_at: Time.utc(2026, 12, 22))
    end

    it "counts the people of the audience by Pacific week, without organizers" do
      expect(review.weeks).to eq([Date.new(2026, 12, 21), Date.new(2026, 12, 14)])
      expect(people_counts).to include("joined" => [0, 2], "applied" => [2, 0], "visited" => [0, 0])
    end

    it "counts a recruiter who came as an engineer among the recruiters too" do
      create(:recruiter).user.update!(audience: "engineer", created_at: Time.utc(2026, 12, 22))
      joined = review.funnel("recruiter").find { it.metric == "joined" }

      expect(joined.people_counts).to eq([2, 0])
    end
  end
end
