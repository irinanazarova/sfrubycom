require "rails_helper"

describe HostProfile do
  it "takes only a source URL that the meetup page can read" do
    expect(build(:host_profile, ruby_source_url: "https://example.com/über")).not_to be_valid
    expect(build(:host_profile, ruby_source_url: "https://example.com/a|b")).not_to be_valid
    expect(build(:host_profile, ruby_source_url: "https:///talks")).not_to be_valid
    expect(build(:host_profile, ruby_source_url: "https://example.com/talks?id=1")).to be_valid
  end
end
