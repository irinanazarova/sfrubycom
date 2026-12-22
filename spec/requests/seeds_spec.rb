require "rails_helper"

describe "db/seeds.rb" do
  before_all { Rails.application.load_seed }

  SitePage.all.map(&:path).each do |path|
    it "opens #{path}" do
      get path

      expect(response).to have_http_status(:ok)
    end
  end

  it "gives each board and list something to show" do
    expect(Company.listed_startups).to be_present
    expect(Company.hosts.where.associated(:host_profile)).to be_present
    expect(Event.next_meetup).to be_present
    expect(Job.live).to be_present
    expect(Conference.upcoming.current_ticket_tier).to be_present
  end

  it "leaves a database that has companies as it is" do
    expect { Rails.application.load_seed }.not_to change { [Company, Event, Talk, Video, Job].map(&:count) }
  end
end
